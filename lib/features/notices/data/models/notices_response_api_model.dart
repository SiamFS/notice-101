import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/models/notice.dart';
import 'notice_api_model.dart';

part 'notices_response_api_model.freezed.dart';
part 'notices_response_api_model.g.dart';

/// The body of `GET /notices`: `{ server_time, notices: [...] }`.
@freezed
abstract class NoticesResponseApiModel with _$NoticesResponseApiModel {
  const NoticesResponseApiModel._();

  const factory NoticesResponseApiModel({
    required DateTime serverTime,
    required List<NoticeApiModel> notices,
  }) = _NoticesResponseApiModel;

  factory NoticesResponseApiModel.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseApiModelFromJson(json);

  NoticeFeed toDomain() => NoticeFeed(
    serverTime: serverTime,
    notices: [for (final notice in notices) notice.toDomain()],
  );
}
