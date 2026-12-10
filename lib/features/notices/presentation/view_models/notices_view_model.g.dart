// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notices screen's data: the loaded feed, or why it couldn't load.
///
/// Errors are always a `Failure`, so the screen can show a kind message
/// instead of raw error text.

@ProviderFor(NoticesViewModel)
final noticesViewModelProvider = NoticesViewModelProvider._();

/// The notices screen's data: the loaded feed, or why it couldn't load.
///
/// Errors are always a `Failure`, so the screen can show a kind message
/// instead of raw error text.
final class NoticesViewModelProvider
    extends $AsyncNotifierProvider<NoticesViewModel, NoticeFeed> {
  /// The notices screen's data: the loaded feed, or why it couldn't load.
  ///
  /// Errors are always a `Failure`, so the screen can show a kind message
  /// instead of raw error text.
  NoticesViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesViewModelHash();

  @$internal
  @override
  NoticesViewModel create() => NoticesViewModel();
}

String _$noticesViewModelHash() => r'940f623b7dce0908d99fcccb6a4c5edf04099b8d';

/// The notices screen's data: the loaded feed, or why it couldn't load.
///
/// Errors are always a `Failure`, so the screen can show a kind message
/// instead of raw error text.

abstract class _$NoticesViewModel extends $AsyncNotifier<NoticeFeed> {
  FutureOr<NoticeFeed> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticeFeed>, NoticeFeed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeFeed>, NoticeFeed>,
              AsyncValue<NoticeFeed>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
