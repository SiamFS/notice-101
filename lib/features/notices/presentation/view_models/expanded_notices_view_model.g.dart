// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expanded_notices_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// IDs of the notices opened in place.
///
/// Kept here rather than in each card, because the list disposes cards
/// that scroll off screen and they would forget they were open. Kept alive
/// for the same reason when a filter hides every card for a moment.

@ProviderFor(ExpandedNoticesViewModel)
final expandedNoticesViewModelProvider = ExpandedNoticesViewModelProvider._();

/// IDs of the notices opened in place.
///
/// Kept here rather than in each card, because the list disposes cards
/// that scroll off screen and they would forget they were open. Kept alive
/// for the same reason when a filter hides every card for a moment.
final class ExpandedNoticesViewModelProvider
    extends $NotifierProvider<ExpandedNoticesViewModel, Set<String>> {
  /// IDs of the notices opened in place.
  ///
  /// Kept here rather than in each card, because the list disposes cards
  /// that scroll off screen and they would forget they were open. Kept alive
  /// for the same reason when a filter hides every card for a moment.
  ExpandedNoticesViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticesViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticesViewModelHash();

  @$internal
  @override
  ExpandedNoticesViewModel create() => ExpandedNoticesViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$expandedNoticesViewModelHash() =>
    r'8320c897d303a6231064960fbdb3aa12e7ccbd31';

/// IDs of the notices opened in place.
///
/// Kept here rather than in each card, because the list disposes cards
/// that scroll off screen and they would forget they were open. Kept alive
/// for the same reason when a filter hides every card for a moment.

abstract class _$ExpandedNoticesViewModel extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether one notice is open, so a card rebuilds only when its own state
/// changes, not when another card opens.

@ProviderFor(isNoticeExpanded)
final isNoticeExpandedProvider = IsNoticeExpandedFamily._();

/// Whether one notice is open, so a card rebuilds only when its own state
/// changes, not when another card opens.

final class IsNoticeExpandedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether one notice is open, so a card rebuilds only when its own state
  /// changes, not when another card opens.
  IsNoticeExpandedProvider._({
    required IsNoticeExpandedFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'isNoticeExpandedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isNoticeExpandedHash();

  @override
  String toString() {
    return r'isNoticeExpandedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as String;
    return isNoticeExpanded(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is IsNoticeExpandedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isNoticeExpandedHash() => r'63861f195909a2ac9aab5abd58843fddcb6b9785';

/// Whether one notice is open, so a card rebuilds only when its own state
/// changes, not when another card opens.

final class IsNoticeExpandedFamily extends $Family
    with $FunctionalFamilyOverride<bool, String> {
  IsNoticeExpandedFamily._()
    : super(
        retry: null,
        name: r'isNoticeExpandedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether one notice is open, so a card rebuilds only when its own state
  /// changes, not when another card opens.

  IsNoticeExpandedProvider call(String id) =>
      IsNoticeExpandedProvider._(argument: id, from: this);

  @override
  String toString() => r'isNoticeExpandedProvider';
}
