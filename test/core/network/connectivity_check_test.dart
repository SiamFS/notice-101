import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/network/connectivity_check.dart';

void main() {
  Future<bool> check(List<ConnectivityResult> results) =>
      hasNetworkConnection(() async => results);

  test('wifi, mobile or ethernet counts as online', () async {
    expect(await check([ConnectivityResult.wifi]), isTrue);
    expect(await check([ConnectivityResult.mobile]), isTrue);
    expect(await check([ConnectivityResult.ethernet]), isTrue);
    expect(
      await check([ConnectivityResult.vpn, ConnectivityResult.wifi]),
      isTrue,
    );
  });

  test('"none" means offline (airplane mode)', () async {
    expect(await check([ConnectivityResult.none]), isFalse);
  });

  test('an empty result means offline', () async {
    expect(await check([]), isFalse);
  });

  test(
    'if the plugin itself fails, assume online and let the request run',
    () async {
      final online = await hasNetworkConnection(
        () async => throw PlatformException(code: 'unavailable'),
      );
      expect(online, isTrue);
    },
  );
}
