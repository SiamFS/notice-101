import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/failures.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/view_models/notices_view_model.dart';

import '../../../../../testing/fakes/fake_notices_repository.dart';

void main() {
  late FakeNoticesRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeNoticesRepository(feed: testFeed([testNotice()]));
    container = ProviderContainer.test(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      // The app turns automatic retry off; tests must see the same errors.
      retry: (retryCount, error) => null,
    );
  });

  /// Starts watching, as the screen does. This runs the first load and
  /// keeps the auto-dispose provider alive.
  void start() => container.listen(noticesViewModelProvider, (_, _) {});

  AsyncValue<Object> state() => container.read(noticesViewModelProvider);

  test('loads the feed from the repository', () async {
    start();
    final feed = await container.read(noticesViewModelProvider.future);
    expect(feed, repository.feed);
    expect(repository.fetchCount, 1);
  });

  test('a failed first load becomes an error holding the Failure', () async {
    repository.failNextFetch = const NetworkFailure();
    start();

    await expectLater(
      container.read(noticesViewModelProvider.future),
      throwsA(isA<NetworkFailure>()),
    );
    expect(state().hasError, isTrue);
    expect(state().hasValue, isFalse);
  });

  test('refresh keeps the previous feed in state while it loads', () async {
    start();
    final oldFeed = await container.read(noticesViewModelProvider.future);
    repository.holdFetch = Completer<void>();

    final refreshing = container
        .read(noticesViewModelProvider.notifier)
        .refresh();

    expect(state().isRefreshing, isTrue);
    expect(state().value, oldFeed);

    repository.holdFetch!.complete();
    await refreshing;
    expect(state().isLoading, isFalse);
    expect(repository.fetchCount, 2);
  });

  test('a failed refresh is an error that still carries the previous feed, '
      'and does not throw', () async {
    start();
    final oldFeed = await container.read(noticesViewModelProvider.future);
    repository.failNextFetch = const NetworkFailure();

    await container.read(noticesViewModelProvider.notifier).refresh();

    expect(state().hasError, isTrue);
    expect(state().value, oldFeed);
  });

  test('retrying after a failed first load has no data to show', () async {
    repository.failNextFetch = const NetworkFailure();
    start();
    await container
        .read(noticesViewModelProvider.future)
        .then((_) {}, onError: (_) {});
    repository.holdFetch = Completer<void>();

    container.invalidate(noticesViewModelProvider);

    expect(state().isLoading, isTrue);
    expect(state().hasValue, isFalse);

    repository.holdFetch!.complete();
    await container.read(noticesViewModelProvider.future);
    expect(state().hasValue, isTrue);
    expect(state().hasError, isFalse);
  });
}
