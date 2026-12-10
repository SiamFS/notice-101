import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'expanded_notices_view_model.g.dart';

/// IDs of the notices opened in place.
///
/// Kept here rather than in each card, because the list disposes cards
/// that scroll off screen and they would forget they were open. Kept alive
/// for the same reason when a filter hides every card for a moment.
@Riverpod(keepAlive: true)
class ExpandedNoticesViewModel extends _$ExpandedNoticesViewModel {
  @override
  Set<String> build() => const {};

  void toggle(String id) {
    state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
  }

  void collapseAll() {
    if (state.isNotEmpty) state = const {};
  }

  void collapse(Iterable<String> ids) {
    if (!ids.any(state.contains)) return;
    state = state.difference(ids.toSet());
  }
}

/// Whether one notice is open, so a card rebuilds only when its own state
/// changes, not when another card opens.
@riverpod
bool isNoticeExpanded(Ref ref, String id) => ref.watch(
  expandedNoticesViewModelProvider.select((ids) => ids.contains(id)),
);
