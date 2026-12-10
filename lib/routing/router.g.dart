// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app has one screen, so one route. go_router is kept because the brief
/// asks for it, and it makes deep links easy to add later.
///
/// Provided rather than a global, so each app start (and each test) gets its
/// own router and navigation state (Flutter architecture recommendations:
/// "Use dependency injection").

@ProviderFor(router)
final routerProvider = RouterProvider._();

/// The app has one screen, so one route. go_router is kept because the brief
/// asks for it, and it makes deep links easy to add later.
///
/// Provided rather than a global, so each app start (and each test) gets its
/// own router and navigation state (Flutter architecture recommendations:
/// "Use dependency injection").

final class RouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// The app has one screen, so one route. go_router is kept because the brief
  /// asks for it, and it makes deep links easy to add later.
  ///
  /// Provided rather than a global, so each app start (and each test) gets its
  /// own router and navigation state (Flutter architecture recommendations:
  /// "Use dependency injection").
  RouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return router(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$routerHash() => r'59e05110214aa82504b0694ecbc5aad796e066dc';
