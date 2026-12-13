import 'package:flutter/services.dart' show PlatformException;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'link_launcher.g.dart';

/// Opens [link] over the app. Returns false if it could not be opened.
typedef LinkLauncher = Future<bool> Function(Uri link);

/// Opens links in a browser panel over the app. A provider, so widget
/// tests can swap in a launcher that records links instead of opening them.
@Riverpod(keepAlive: true)
LinkLauncher linkLauncher(Ref ref) => openInBrowserPanel;

/// Shows the link in the browser's own panel (Custom Tabs on Android,
/// Safari's on iOS), so closing it leads straight back to the notices.
///
/// Calls `launchUrl` directly instead of asking `canLaunchUrl` first: the
/// package's docs recommend that, and on Android 11+ the check would also
/// need `<queries>` entries in the manifest. `launchUrl` reports failure by
/// returning false or by throwing, so both become false here.
Future<bool> openInBrowserPanel(Uri link) async {
  try {
    return await launchUrl(link, mode: LaunchMode.inAppBrowserView);
  } on PlatformException {
    return false;
  }
}
