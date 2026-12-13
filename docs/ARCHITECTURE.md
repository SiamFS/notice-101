# Architecture

How Notice 101 is put together, and why. The [README](../README.md) covers running the app and the main decisions. This page is for reading the code. The [plans](plans/README.md) explain how each part was designed, and [UX design](UX_DESIGN.md) covers the screen.

- [Layers](#layers)
- [Folder map](#folder-map)
- [Mock API](#mock-api)
- [State](#state)
- [Where read state lives](#where-read-state-lives)
- [What happens on a tap](#what-happens-on-a-tap)
- [Which view the screen shows](#which-view-the-screen-shows)
- [Language and theme](#language-and-theme)
- [Tests by layer](#tests-by-layer)

## Layers

The app follows Flutter's [architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations) and the naming of its [Compass case study](https://docs.flutter.dev/app-architecture/case-study).

| Layer | Holds | May not import |
|---|---|---|
| `presentation/` | Screen, widgets, view models | `data/` |
| `domain/` | Models, failures, the `NoticesRepository` contract | Flutter UI, Dio, storage, `presentation/` |
| `data/` | Mock API, API client, storage, repository implementation | `presentation/` |
| `core/` | Theme, number formatting, Dio, connectivity, debug switches | any feature |

[`config/dependencies.dart`](../lib/config/dependencies.dart) is the one file that connects the layers. It builds the mock API, the storage service and the repository, and `main.dart` passes the result to `ProviderScope`. A real backend would drop the `dioProvider` override there.

Riverpod appears in the domain once, in [`notices_repository.dart`](../lib/features/notices/domain/repositories/notices_repository.dart). The provider sits next to the interface it exposes, so view models can read it without knowing about `data/`.

[`architecture_test.dart`](../test/architecture_test.dart) reads the import lines and fails CI if one of these rules is broken.

## Folder map

```
lib/
  main.dart                  starts the app and turns off Riverpod's automatic retry
  app/app.dart               MaterialApp.router, themes, locale
  config/dependencies.dart   connects the data layer to the rest
  routing/router.dart        go_router as a provider, one route
  core/
    debug/                   "fail next load" and "fail next save"
    l10n/                    supported languages, Bangla digits
    links/                   opens an attachment in a panel over the app
    network/                 Dio client, connectivity check
    theme/                   light and dark themes, colour and spacing tokens
  features/notices/
    data/
      mock/                  the fake server, inside Dio
      models/                JSON shape and toDomain()
      services/              API client, read state on the phone
      repositories/          NoticesRepositoryRemote
    domain/
      models/                Notice, NoticeFeed, NoticeCategory
      repositories/          NoticesRepository (the contract)
      failures.dart          NetworkFailure, ServerFailure, UnknownFailure
      relative_time.dart     "2 h ago", "Yesterday", "Mon" as values, not text
    presentation/
      view_models/           state and user actions
      widgets/               the screen and its parts
```

## Mock API

[`MockNoticesAdapter`](../lib/features/notices/data/mock/mock_notices_adapter.dart) is a Dio `HttpClientAdapter`. The app sends real Dio requests, and the adapter answers them from [`assets/mock/notices.json`](../assets/mock/notices.json).

| Call | Returns |
|---|---|
| `GET /notices` | `200 { server_time, notices: [...] }` |
| `GET /notices?filter=unread` | the same shape, unread notices only |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` |
| `POST /notices/{id}/unread` | `200 { id, is_read: false }` |
| `POST /notices/read-all` | `200 { updated: <count> }` |

The brief lists every call except `unread`, which I added for the swipe. An unknown route or id returns 404, and an unknown filter returns 400.

Each request goes through the same steps:

1. Wait 5 seconds (`kMockDelay`).
2. No connection: fail with a connection error.
3. Unknown route: 404.
4. Debug switch on: turn it off and return 500.
5. Answer from memory.

The switch comes after the connection check, so an offline attempt doesn't use it up.

The repository turns every error into one of three failures, so raw error text never reaches the screen:

| What went wrong | Failure |
|---|---|
| No connection, or a timeout | `NetworkFailure` |
| An error status from the server | `ServerFailure(statusCode)` |
| Anything else, such as unreadable data | `UnknownFailure` |

## State

```mermaid
flowchart TD
    REPO[NoticesRepository] --> FEED[NoticesViewModel<br/>the feed from the server]
    FEED --> SHOWN[displayedNotices]
    READ[NoticeReadViewModel<br/>changes made on this phone] --> SHOWN
    SHOWN --> LIST[visibleNotices]
    SHOWN --> COUNT[unreadCount]
    SHOWN --> CAN[canMarkAllRead]
    READ --> CAN
    FILTER[NoticeFilterViewModel<br/>selected chip] --> LIST
    OPEN[ExpandedNoticesViewModel<br/>open cards] --> LIST
```

The boxes named `...ViewModel` hold state. The others are computed from them, so the unread count can't disagree with the list.

**Why there are two view models for notices.** Pull to refresh rebuilds `NoticesViewModel`. If a save were running inside it at that moment, the save would lose its way to roll back, because Riverpod 3 throws when a rebuilt provider's `Ref` is used. `NoticeReadViewModel` is never rebuilt, so a refresh during a save neither hides the change nor breaks the rollback.

## Where read state lives

| Place | Holds | Lasts |
|---|---|---|
| Mock server memory | `is_read` for each notice | Until the app closes |
| Phone storage | Two sets of ids, read and unread | Across restarts |
| `NoticeReadState.overrides` | Changes made in this run, saving or saved | Until the app closes |

When they differ, `overrides` wins, then the phone, then the server. The repository joins the first two, and `displayedNotices` adds the third.

The phone is written only after the server confirms, so a failed save leaves nothing to clean up. If the server confirms and the phone's storage then fails, the notice stays read: rolling back a confirmed save would show the wrong state.

On startup the mock server loads the phone's saved sets, so the two agree after a restart.

## What happens on a tap

1. `openOrClose(id)` opens the card. Closing a card sends nothing.
2. `markRead(id)` stops here if the notice is already read or is being saved. This is the double-tap guard.
3. The notice goes into `overrides` and `pendingIds`. The card, the "New" label and the count change at once.
4. The repository saves it.
5. **Saved:** the id leaves `pendingIds`.
6. **Failed:** the previous value comes back, the card closes, and the screen gets a `MarkReadFailed` event. It shows the snackbar with RETRY.

**Mark all read** uses the same save path with every unread id. It is off while any save is running, and a failure restores only the notices it changed.

**Swipe** flips a notice between read and unread. Once the save succeeds, a `SwipeSaved` event offers UNDO, which is a normal save in the other direction.

Events are new objects each time, so the same notice failing twice shows the snackbar twice. View models never touch `BuildContext`. The screen listens and shows the snackbar.

## Which view the screen shows

Checked in this order:

1. The last load failed and nothing is loading: error view.
2. A feed has loaded: the list, or the empty or caught-up view.
3. Otherwise: skeleton.

The error comes first because Riverpod keeps the old data after a failed refresh, and going offline should always end in the same place. During a refresh the list stays on screen. Every one of these views except the skeleton can be pulled to refresh.

Under the Unread filter, a notice opened there stays listed until it is closed, so it doesn't vanish while being read.

## Language and theme

Interface text is in [`en.json`](../assets/translations/en.json) and [`bn.json`](../assets/translations/bn.json), and a test checks that both have the same keys. Each notice keeps both languages, so switching needs no reload. Counts and times use Bangla digits in Bangla.

Widgets take colours and spacing from the theme: `ColorScheme`, plus the [`AppColors`](../lib/core/theme/app_colors.dart) and [`AppSpacing`](../lib/core/theme/app_spacing.dart) extensions. The app follows the phone's light or dark setting.

## Tests by layer

| What | Where |
|---|---|
| Mock API, JSON, storage, repository | [`test/features/notices/data`](../test/features/notices/data) |
| Models and relative time | [`test/features/notices/domain`](../test/features/notices/domain) |
| View models: optimistic saves, rollback, filters | [`test/features/notices/presentation/view_models`](../test/features/notices/presentation/view_models) |
| Screen and widgets | [`test/features/notices/presentation/widgets`](../test/features/notices/presentation/widgets) |
| The real wiring, including a restart | [`test/config/dependencies_test.dart`](../test/config/dependencies_test.dart) |
| Layer rules | [`test/architecture_test.dart`](../test/architecture_test.dart) |
| Full flows on a device | [`integration_test/read_flow_test.dart`](../integration_test/read_flow_test.dart) |

The fake repository and the test app helper are in [`testing/`](../testing).
