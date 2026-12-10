import 'package:flutter/services.dart' show PlatformException;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'link_launcher.g.dart';

/// Opens [link] outside the app. Returns false if nothing on the phone
/// could open it.
typedef LinkLauncher = Future<bool> Function(Uri link);

/// Opens links in the phone's browser or PDF viewer. A provider, so widget
/// tests can swap in a launcher that records links instead of opening them.
@Riverpod(keepAlive: true)
LinkLauncher linkLauncher(Ref ref) => openInExternalApp;

/// Calls `launchUrl` directly instead of asking `canLaunchUrl` first: the
/// package's docs recommend that, and on Android 11+ the check would also
/// need `<queries>` entries in the manifest. `launchUrl` reports failure by
/// returning false or by throwing, so both become false here.
Future<bool> openInExternalApp(Uri link) async {
  try {
    return await launchUrl(link, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}
