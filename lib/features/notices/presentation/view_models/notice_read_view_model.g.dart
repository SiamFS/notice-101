// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_read_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Marks notices read or unread optimistically and rolls back a failed
/// save.
///
/// Kept apart from the feed and alive for the whole run, because pull to
/// refresh rebuilds the feed: a refresh during a save must neither undo the
/// optimistic change (the server may still say otherwise) nor stop the save
/// from rolling back if it fails.

@ProviderFor(NoticeReadViewModel)
final noticeReadViewModelProvider = NoticeReadViewModelProvider._();

/// Marks notices read or unread optimistically and rolls back a failed
/// save.
///
/// Kept apart from the feed and alive for the whole run, because pull to
/// refresh rebuilds the feed: a refresh during a save must neither undo the
/// optimistic change (the server may still say otherwise) nor stop the save
/// from rolling back if it fails.
final class NoticeReadViewModelProvider
    extends $NotifierProvider<NoticeReadViewModel, NoticeReadState> {
  /// Marks notices read or unread optimistically and rolls back a failed
  /// save.
  ///
  /// Kept apart from the feed and alive for the whole run, because pull to
  /// refresh rebuilds the feed: a refresh during a save must neither undo the
  /// optimistic change (the server may still say otherwise) nor stop the save
  /// from rolling back if it fails.
  NoticeReadViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeReadViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeReadViewModelHash();

  @$internal
  @override
  NoticeReadViewModel create() => NoticeReadViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeReadState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeReadState>(value),
    );
  }
}

String _$noticeReadViewModelHash() =>
    r'07ced32b801676ffcf67c1885e39699b99d37d07';

/// Marks notices read or unread optimistically and rolls back a failed
/// save.
///
/// Kept apart from the feed and alive for the whole run, because pull to
/// refresh rebuilds the feed: a refresh during a save must neither undo the
/// optimistic change (the server may still say otherwise) nor stop the save
/// from rolling back if it fails.

abstract class _$NoticeReadViewModel extends $Notifier<NoticeReadState> {
  NoticeReadState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeReadState, NoticeReadState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeReadState, NoticeReadState>,
              NoticeReadState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The feed's notices with this phone's changes applied. Null until the
/// feed has loaded. The list, the filters and the badges all read this.

@ProviderFor(displayedNotices)
final displayedNoticesProvider = DisplayedNoticesProvider._();

/// The feed's notices with this phone's changes applied. Null until the
/// feed has loaded. The list, the filters and the badges all read this.

final class DisplayedNoticesProvider
    extends $FunctionalProvider<List<Notice>?, List<Notice>?, List<Notice>?>
    with $Provider<List<Notice>?> {
  /// The feed's notices with this phone's changes applied. Null until the
  /// feed has loaded. The list, the filters and the badges all read this.
  DisplayedNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'displayedNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$displayedNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice>? create(Ref ref) {
    return displayedNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>?>(value),
    );
  }
}

String _$displayedNoticesHash() => r'8f08a33950d76b6fd3ddd7214468358b134bf57f';

/// Whether "Mark all read" can run: something is unread and no save is in
/// flight.

@ProviderFor(canMarkAllRead)
final canMarkAllReadProvider = CanMarkAllReadProvider._();

/// Whether "Mark all read" can run: something is unread and no save is in
/// flight.

final class CanMarkAllReadProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether "Mark all read" can run: something is unread and no save is in
  /// flight.
  CanMarkAllReadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'canMarkAllReadProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$canMarkAllReadHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return canMarkAllRead(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$canMarkAllReadHash() => r'fd7611ea1d5ea0b7c324cf341446ba14a06357bd';
