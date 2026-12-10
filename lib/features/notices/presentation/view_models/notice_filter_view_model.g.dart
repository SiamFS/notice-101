// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_filter_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The selected chip. Filtering happens on the loaded list, so switching
/// chips is instant and sends no request.
///
/// Kept alive so the choice survives moments when no chip is on screen,
/// such as a retry after an error.

@ProviderFor(NoticeFilterViewModel)
final noticeFilterViewModelProvider = NoticeFilterViewModelProvider._();

/// The selected chip. Filtering happens on the loaded list, so switching
/// chips is instant and sends no request.
///
/// Kept alive so the choice survives moments when no chip is on screen,
/// such as a retry after an error.
final class NoticeFilterViewModelProvider
    extends $NotifierProvider<NoticeFilterViewModel, NoticeFilter> {
  /// The selected chip. Filtering happens on the loaded list, so switching
  /// chips is instant and sends no request.
  ///
  /// Kept alive so the choice survives moments when no chip is on screen,
  /// such as a retry after an error.
  NoticeFilterViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeFilterViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeFilterViewModelHash();

  @$internal
  @override
  NoticeFilterViewModel create() => NoticeFilterViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeFilter>(value),
    );
  }
}

String _$noticeFilterViewModelHash() =>
    r'b0d0088fe47db6e84c82457c4d38525b82f8724e';

/// The selected chip. Filtering happens on the loaded list, so switching
/// chips is instant and sends no request.
///
/// Kept alive so the choice survives moments when no chip is on screen,
/// such as a retry after an error.

abstract class _$NoticeFilterViewModel extends $Notifier<NoticeFilter> {
  NoticeFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeFilter, NoticeFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeFilter, NoticeFilter>,
              NoticeFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The notices the list shows under the selected filter, in feed order.
/// Null until the feed has loaded, so the screen can tell "nothing loaded
/// yet" from "nothing matches".

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// The notices the list shows under the selected filter, in feed order.
/// Null until the feed has loaded, so the screen can tell "nothing loaded
/// yet" from "nothing matches".

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>?, List<Notice>?, List<Notice>?>
    with $Provider<List<Notice>?> {
  /// The notices the list shows under the selected filter, in feed order.
  /// Null until the feed has loaded, so the screen can tell "nothing loaded
  /// yet" from "nothing matches".
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice>? create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>?>(value),
    );
  }
}

String _$visibleNoticesHash() => r'd5347382d480ca10b94d5b63133835a9e71ec37f';

/// Unread notices across the whole feed, whatever the filter. Computed
/// from the list rather than stored, so it can never disagree with it.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// Unread notices across the whole feed, whatever the filter. Computed
/// from the list rather than stored, so it can never disagree with it.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Unread notices across the whole feed, whatever the filter. Computed
  /// from the list rather than stored, so it can never disagree with it.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'ef425228bac53274f493eaa07066ecece18f9be5';
