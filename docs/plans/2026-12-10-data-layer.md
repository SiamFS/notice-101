# Plan: data layer (`feature/data-layer`)

A mock API that behaves like a real server, and read state that survives a restart. The plan is based on the brief, the existing code, and the docs for Dio, freezed 4, Riverpod 3, shared_preferences and connectivity_plus.

## Why this approach

Loading, failures, going offline and saved state are all network behaviours. So the mock behaves like a server instead of returning a list.

| Choice | Why it fits this app | The other way |
|---|---|---|
| A mock inside Dio (`HttpClientAdapter`) | The real request, parsing and error code runs. A real backend only replaces the adapter | A fake class that returns a list. Simpler, but Dio and the error handling would never run |
| Failures only from a switch or being offline | Each error can be shown on demand, and tests give the same result every time | Random failures, which the brief rules out |
| Save on the phone only after the server confirms | A failed save leaves nothing to undo | Save first and delete on failure. Closing the app in between would leave a wrong value |
| `shared_preferences` | The data is a small set of ids | A database, which is more setup than a few strings need |
| A fixed `server_time` in the data | "2 h ago" and "Yesterday" match the wireframe on any day | The phone's clock. Every notice would slowly become weeks old |
| The offline error comes after the delay | Retry visibly loads again before failing | Fail at once, which makes Retry look broken |

**What it costs:** more code than a hard-coded list, and the demo's clock never moves.

## 1. Implementation plan

The order follows the dependencies: domain first, then data, then wiring. Tests are written before each piece.

| # | File | What and why |
|---|---|---|
| 1 | `pubspec.yaml` | Register `assets/mock/`. Add the test-only package `shared_preferences_platform_interface`, which gives an in-memory store for testing the read-ID store. No new app packages. |
| 2 | `assets/mock/notices.json` | `server_time` plus 12 notices. `n_001`–`n_005` come from the brief, with the Bangla typed from the rendered page. `n_006`–`n_012` are new. `published_at` is a full date-time with timezone. At least one notice has a `link`, for the later bonus. The wireframe's "2 h ago / Yesterday / Mon / Sun" spread is matched. |
| 3 | `domain/entities/notice_category.dart` | Enum: `classes`, `exams`, `general`. |
| 4 | `domain/entities/notice.dart` | freezed `Notice` (id, category, titles and bodies in en and bn, `publishedAt`, `isRead`, `link`). Also `NoticeFeed { serverTime, notices }`, because relative time needs `server_time`. Text helpers pick `title_bn` or `title_en` from a language code, so domain needs no Flutter `Locale`. |
| 5 | `domain/relative_time.dart` | Pure logic. Turns `publishedAt` and `serverTime` into one of: just now, N min ago, N h ago, Yesterday, a weekday, or a date. Text and digits are added later, in the UI branch. |
| 6 | `domain/failures.dart` | Sealed `Failure` with three cases: `NetworkFailure`, `ServerFailure(statusCode)`, `UnknownFailure`. |
| 7 | `domain/repositories/notices_repository.dart` | Abstract `fetchNotices()`, `markRead(id)` and `markAllRead(ids)`, plus `noticesRepositoryProvider`, which throws until `main.dart` overrides it. This is the one Riverpod import allowed in the domain. |
| 8 | `core/debug/debug_switches.dart` | `failNextLoad` and `failNextSave`. Each one switches itself off after it fires once. Shared with the UI through a keep-alive provider. |
| 9 | `core/l10n/localized_number.dart` | Formats numbers with `intl` `NumberFormat`, giving Bangla digits (১২) in `bn`. Needed now because this branch tests Bangla digits. |
| 10 | `core/network/dio_provider.dart` | `createDio(adapter)` with a base URL, plus a keep-alive `dioProvider`. Timeouts sit above the 5-second delay (see edge cases). |
| 11 | `data/models/notice_dto.dart`, `notices_response_dto.dart` | freezed and json classes with snake_case keys, plus `toEntity()`. |
| 12 | `data/mock/mock_notices_adapter.dart` | The four routes, 404, `kMockDelay`, the debug switches, an offline check and the `// EMPTY-STATE TOGGLE:` line. Delay, connection check, file loading and saved read IDs are all passed in, so tests never really wait. |
| 13 | `data/datasources/notices_remote_data_source.dart` | Dio calls only. Turns `DioException` into a `Failure`. |
| 14 | `data/datasources/read_state_local_data_source.dart` | `SharedPreferencesAsync`, key `read_notice_ids`. Returns `Set<String>`. |
| 15 | `data/repositories/notices_repository_impl.dart` | On load, a notice counts as read if the server says so **or** its ID is saved on the phone. After the server confirms a save, the ID is saved on the phone. |
| 16 | `lib/main.dart` | Builds the adapter, Dio, both data sources and the repository, then overrides `noticesRepositoryProvider`. Automatic retry is already turned off there. |
| 17 | `test/features/notices/...` | Unit tests (section 2 below). |

**Pending saves:** the "saving now" IDs belong to the controller, which arrives in `feature/optimistic-read`. This branch only joins server state and phone state.

## 2. Situations (each one gets a test)

1. **First launch.** GET waits 5 s and returns 12 notices. The UI shows 4 unread (n_001, n_003, plus my new ones).
2. **Unread filter on the server.** `?filter=unread` returns only `is_read: false`, in the same shape.
3. **Mark one read.** POST `/notices/n_001/read` returns `{id, is_read: true}`, the ID is saved on the phone, and the next GET shows it as read.
4. **Mark all read.** POST `/notices/read-all` returns `{updated: N}`, where N counts only the ones that changed. All IDs are saved on the phone and the next GET has 0 unread.
5. **Restart.** The mock server's memory is gone. It reloads the JSON and takes the read IDs saved on the phone, so the server and the phone agree.
6. **Fail next load.** The next GET fails once and the one after succeeds.
7. **Fail next save.** The next POST fails once (single or mark-all), the ID is **not** saved, and the server state doesn't change.
8. **Airplane mode.** Every request fails with a connection error, which becomes a `NetworkFailure`. Requests work again after reconnecting.
9. **Empty toggle.** Commenting out one line returns `notices: []`, and the repository returns an empty list, not an error.
10. **Language switch.** Nothing is reloaded, because each notice carries both languages.

## 3. Edge cases and how each is handled

**Mock server**
- **Unknown route or wrong method** (e.g. `GET /notices/x/read`): 404.
- **`POST /notices/n_999/read`** (ID doesn't exist): 404, so a bad ID can't count as success.
- **Marking a notice that's already read:** 200 and nothing changes. Repeating the call is safe.
- **Mark-all with nothing unread:** `{updated: 0}`.
- **`?filter=foo`:** 400. Unknown input is rejected, not silently ignored.
- **Two GETs before the JSON has loaded:** the file is loaded once and both share the result.
- **A POST finishes while a GET is waiting:** the GET builds its answer *after* the delay, so it shows the newest state.
- **Changing data handed out by the server:** the mock answers from its own copy and returns fresh copies, so outside code can't change its memory.
- **When the debug switch is used up:** when the request *arrives*. Turning the switch on while a request is already waiting affects the next request, not that one.
- **When the offline check runs:** after the delay. That way Retry in airplane mode shows the skeleton again before the error. See Decisions below.
- **Bangla text:** sent as UTF-8 with `content-type: application/json; charset=utf-8`. A test checks that a `bn` title survives the full round trip.
- **Dio timeouts:** Dio's own adapter applies timeouts, but our custom adapter doesn't, so they don't fire here. The receive timeout is still set to 15 s, above the 5 s delay, so swapping in a real server later can't make every request time out.

**Connection check**
- `connectivity_plus` returns a list. Offline means the list is empty or contains only `none`.
- If the plugin itself throws (tests or unsupported platforms), the app counts as online and the request runs, rather than blocking the app.
- The check sees the network interface, not real internet. Wi-Fi with no internet counts as "online". That's fine for a mock and will be listed as a known limit in the README.

**Parsing and mapping**
- **Unknown category:** the load fails with `UnknownFailure`. I'd rather fail loudly than show a notice in the wrong category.
- **Bad `published_at` or a missing required field:** the load fails with `UnknownFailure`. The user only ever sees the friendly error view.
- **`link` missing or empty:** becomes `null`.
- **Notice with a future date** (clock skew): shown as "just now", never "in −3 min".
- **Yesterday and weekday labels:** both times are converted to the device's local calendar. A test checks the midnight boundary.

**Saving read IDs on the phone**
- **Phone storage fails to save after the server confirmed:** the result still counts as success, because the server has it, and the error is logged in debug only. Rolling back a confirmed save would be wrong.
- **Phone storage fails to read, or holds bad data:** treated as an empty set. The load continues with the server's state instead of failing.
- **Read IDs stored on the phone that aren't in the feed:** ignored, and the set is never trimmed.
- **Only adding, never removing:** the core features only ever mark notices read. The swipe-to-unread bonus would need a remove method, which gets added only if we build that bonus.
- **easy_localization uses the older SharedPreferences API.** We use `SharedPreferencesAsync` with a different key. They are separate stores, so they can't clash.

**Errors**
- **Connection errors and timeouts** become `NetworkFailure`.
- **4xx/5xx responses** become `ServerFailure(code)`.
- **Anything else** becomes `UnknownFailure`. Raw text from `DioException` never reaches the domain layer.

## 4. Audit

**Layer rules**
- `presentation/` imports nothing from `data/`. Nothing in presentation changes on this branch.
- `domain/` has no Flutter, Dio or shared_preferences imports. It imports Riverpod only in the provider file, the one allowed exception.
- `data/` imports only domain and core.
- `core/` imports nothing from features.
- A test checks the same rule, so CI enforces it.

**Matches the brief**
- Repository plus mock: *Must have* 1.
- 5 s delay: Must have, States.
- The four routes and their shapes: *Mock API* table.
- Memory flags, and GET showing new state after a save: *Keep the Read State*.
- Saving to local storage: *Must have* 4 and *Keep the Read State*.
- Switches that fail once, no random errors: *Data*.
- Offline error: States 3.
- Empty toggle: States 2.
- 12 notices in en and bn: *Data*.
- freezed and dio: *Stack*.
- Fictional data: *Keep the Read State*.

**Choices where the brief is silent**
- The `server_time` value.
- Full date-times for `published_at`.
- The status codes 400 and 404.
- Unknown category treated as a failure.
- When the offline check runs.

**Risks**
1. **Bangla typos.** It is typed from the rendered page and read over. A test also checks no `bn` field is empty or contains Latin letters.
2. **freezed 4 syntax.** Classes must be written `abstract class X with _$X`, per the freezed README at line 210.
3. **Generated files.** Generated files must be committed. CI already fails if they're out of date.
4. **Android permission.** connectivity_plus should add `ACCESS_NETWORK_STATE` to the Android manifest by itself. The merged manifest confirms it.
5. **Mocking in tests.** `SharedPreferencesAsync` needs the in-memory store in tests. That's the one new test-only package.

**What could break**
- `app_smoke_test.dart` pumps the app without overrides. It still works, because the screen doesn't read the repository yet.

## 5. Optimisation

- The JSON is parsed once and kept in memory, with no reading the file on every request.
- The phone's read IDs are a `Set`, so lookups are fast.
- Mapping happens once per load.
- Entities are immutable freezed classes, so equality is cheap later for Riverpod `select`.
- There are no extra helper layers: two data sources, one repository and one adapter. Everything that would make tests slow or unreliable is passed in (delay, clock, connection check, file loader).

## Tests (written before the code)

- **Mock adapter:** each route; 404 for unknown route and ID; 400 for a bad filter; a POST then GET shows the new state; `updated` counts only changes; seeding from the phone's IDs; empty toggle.
- **Debug switches:** each fails exactly once.
- **Offline:** a connection error; plugin throwing means online.
- **Mapping:** DTO to entity; unknown category; bad date; empty `link`.
- **Failures:** each `DioException` type maps to the right `Failure`.
- **Repository:** joins server state with phone state; saves only after success; a phone-storage write error still counts as success; a phone-storage read error gives an empty set.
- **Relative time:** each range, the midnight boundary, future dates.
- **Bangla digits:** `localizedNumber`.
- **Asset:** 12 unique IDs, every category present, all en and bn fields filled.
- **Layer rule:** no presentation→data imports.

## Commits

1. `feat(notices): add domain entities, failures and repository contract`
2. `feat(notices): add mock API adapter with debug switches and mock data`
3. `feat(notices): add repository with local read state and wire it in main`

## Decisions

1. **What time is `server_time`?** **A fixed demo time stored in the JSON**, e.g. `2026-12-10T12:00:00+06:00`. "2 h ago / Yesterday / Mon" then always match the wireframe, and screenshots and tests stay the same every run. The trade-off is that time doesn't move forward. The other option is the current time, but then every notice drifts to "a month ago" over time.
2. **When should the offline error appear?** **After the 5 s delay**, so Retry visibly loads again. The other option is to fail immediately, like a real network, but then the error appears with no visible loading.

---

## As built
The behaviour matches the plan, and some names changed. Matches: the 4 routes, 404 for unknown routes and IDs, 400 for an unknown filter, `kMockDelay` 5 s, offline check after the delay, the `// EMPTY-STATE TOGGLE:` line, database loaded once and shared, mark-all `updated` counts only changes, mock seeded from saved read IDs, fixed `server_time` 2026-12-10T12:00:00+06:00, 12 notices, unknown category → `UnknownFailure`, future dates → "just now", storage read failure → empty set, phone save failure after server OK still counts as success, timeouts 10 s connect / 15 s receive.

| Plan said | Code now | Why |
|---|---|---|
| `domain/entities/`, `*_dto.dart`, `toEntity()` | `domain/models/`, `data/models/notice_api_model.dart`, `notices_response_api_model.dart`, `toDomain()` | Compass naming, used from the first data-layer commits (db88012, 437be2a, 0e392f3) |
| `data/datasources/notices_remote_data_source.dart` | `data/services/notices_api_client.dart` (Dio calls only) | Compass naming, from the first data-layer commits (0e392f3) |
| `read_state_local_data_source.dart` | `data/services/read_state_storage_service.dart` | Compass naming, from the first data-layer commits (0e392f3) |
| `notices_repository_impl.dart` | `data/repositories/notices_repository_remote.dart` | Compass naming, from the first data-layer commits (0e392f3) |
| data source maps `DioException` → `Failure` | the repository does it (`failureFromError` + `_guard`) | one place for error mapping |
| wiring in `lib/main.dart` | `lib/config/dependencies.dart` `appOverrides()`, tested by `test/config/dependencies_test.dart` | composition root, testable |
| debug switch used up when the request arrives | used up after the delay, only by an online request to a real route | offline attempts or typos don't swallow it (tested) |
| 4 unread on first launch, at least 1 link | 5 unread (n_001, n_003, n_006, n_007, n_010), 3 links (n_006, n_009, n_012) | data written later |
| (not planned) | storage writes queued; failed asset load retried next request | two saves at once must not lose an update |
| (not planned) | `test/architecture_test.dart` has 6 rules | enforce all layer rules, not only presentation → data |
| 3 commits | 3 feat + refactor 5ff4475, docs 4713ac6, fix 4e1ee2f, ci 9a92e7b | follow-ups on the same branch |

Note: `NoticesApiClient` never calls `?filter=unread`; the endpoint exists only in the mock because filtering is client-side.
