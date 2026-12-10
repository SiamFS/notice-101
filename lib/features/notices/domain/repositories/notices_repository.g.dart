// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Declared next to the interface so presentation can read it without
/// importing the data layer. `config/dependencies.dart` overrides it with
/// the real implementation; reaching this body means that override is
/// missing.

@ProviderFor(noticesRepository)
final noticesRepositoryProvider = NoticesRepositoryProvider._();

/// Declared next to the interface so presentation can read it without
/// importing the data layer. `config/dependencies.dart` overrides it with
/// the real implementation; reaching this body means that override is
/// missing.

final class NoticesRepositoryProvider
    extends
        $FunctionalProvider<
          NoticesRepository,
          NoticesRepository,
          NoticesRepository
        >
    with $Provider<NoticesRepository> {
  /// Declared next to the interface so presentation can read it without
  /// importing the data layer. `config/dependencies.dart` overrides it with
  /// the real implementation; reaching this body means that override is
  /// missing.
  NoticesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesRepository create(Ref ref) {
    return noticesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesRepository>(value),
    );
  }
}

String _$noticesRepositoryHash() => r'a27efa5422ce83c4930f457855b80abdaecea367';
