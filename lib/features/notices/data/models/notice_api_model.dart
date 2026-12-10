import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/models/notice.dart';
import '../../domain/models/notice_category.dart';

part 'notice_api_model.freezed.dart';
part 'notice_api_model.g.dart';

/// One notice exactly as the API sends it (snake_case keys).
@freezed
abstract class NoticeApiModel with _$NoticeApiModel {
  const NoticeApiModel._();

  const factory NoticeApiModel({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeApiModel;

  factory NoticeApiModel.fromJson(Map<String, dynamic> json) =>
      _$NoticeApiModelFromJson(json);

  /// Throws if [category] is not one the app knows: showing a notice in the
  /// wrong category would be worse than the friendly error view.
  Notice toDomain() => Notice(
    id: id,
    category: NoticeCategory.values.byName(category),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isRead,
    link: _parseLink(link),
  );

  /// Only an absolute http or https address counts as a link. Anything
  /// else (empty, relative, `javascript:`, `mailto:`) is treated as no link,
  /// so the UI never shows an attachment chip that can't open or that
  /// would run something other than a web page.
  static Uri? _parseLink(String? raw) {
    final uri = Uri.tryParse(raw?.trim() ?? '');
    final isWeb =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    return isWeb ? uri : null;
  }
}
