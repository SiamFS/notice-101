import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/failures.dart';
import '../../domain/models/notice.dart';
import '../../domain/repositories/notices_repository.dart';

part 'notices_view_model.g.dart';

/// The notices screen's data: the loaded feed, or why it couldn't load.
///
/// Errors are always a `Failure`, so the screen can show a kind message
/// instead of raw error text.
///
/// Kept alive because the read layer (`NoticeReadViewModel`, kept alive)
/// reads it, and a kept-alive provider must not use one that can be
/// disposed. The app's only screen needs it for the whole run anyway.
@Riverpod(keepAlive: true)
class NoticesViewModel extends _$NoticesViewModel {
  @override
  Future<NoticeFeed> build() =>
      ref.watch(noticesRepositoryProvider).fetchNotices();

  /// Loads the feed again for pull to refresh. The old feed stays in state
  /// while loading, so the list doesn't flash back to skeletons.
  /// If the load fails the state is an error, and the screen shows the error
  /// view, the same as when the first load fails.
  ///
  /// Never throws: a failure ends up in state, where the screen reacts to
  /// it. Completing normally lets the refresh spinner stop either way.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Failure {
      // Already in state.
    }
  }
}
