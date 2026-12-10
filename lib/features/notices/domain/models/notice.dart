import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_category.dart';

part 'notice.freezed.dart';

/// One notice as the UI sees it. Both languages are kept, so switching
/// language needs no reload.
@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    Uri? link,
  }) = _Notice;

  /// Takes a language code rather than a Flutter `Locale`, so the domain
  /// layer stays free of Flutter. Anything other than Bangla falls back to
  /// English, the app's fallback locale.
  String title(String languageCode) =>
      _isBangla(languageCode) ? titleBn : titleEn;

  String body(String languageCode) => _isBangla(languageCode) ? bodyBn : bodyEn;

  /// What the attachment chip says: the file name at the end of [link], or
  /// the site's name when the link has no path. Null without a link.
  String? get attachmentName {
    final link = this.link;
    if (link == null) return null;
    return link.pathSegments.lastWhere(
      (segment) => segment.isNotEmpty,
      orElse: () => link.host,
    );
  }

  static bool _isBangla(String languageCode) => languageCode == 'bn';
}

/// A loaded list of notices plus the server's clock. Relative times
/// ("2 h ago") are measured against [serverTime], not the phone's clock,
/// so a phone with the wrong time still shows sensible ages.
@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const factory NoticeFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticeFeed;
}
