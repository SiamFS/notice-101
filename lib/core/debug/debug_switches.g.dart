// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debug_switches.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One shared instance for the whole app run, so the switch the UI sets is
/// the one the mock API reads.

@ProviderFor(debugSwitches)
final debugSwitchesProvider = DebugSwitchesProvider._();

/// One shared instance for the whole app run, so the switch the UI sets is
/// the one the mock API reads.

final class DebugSwitchesProvider
    extends $FunctionalProvider<DebugSwitches, DebugSwitches, DebugSwitches>
    with $Provider<DebugSwitches> {
  /// One shared instance for the whole app run, so the switch the UI sets is
  /// the one the mock API reads.
  DebugSwitchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugSwitchesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugSwitchesHash();

  @$internal
  @override
  $ProviderElement<DebugSwitches> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DebugSwitches create(Ref ref) {
    return debugSwitches(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DebugSwitches value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DebugSwitches>(value),
    );
  }
}

String _$debugSwitchesHash() => r'f273caabf916486fb0f480aebdf13a385e5b5a02';
