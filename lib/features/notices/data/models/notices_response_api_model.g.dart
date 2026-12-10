// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_response_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticesResponseApiModel _$NoticesResponseApiModelFromJson(
  Map<String, dynamic> json,
) => _NoticesResponseApiModel(
  serverTime: DateTime.parse(json['server_time'] as String),
  notices: (json['notices'] as List<dynamic>)
      .map((e) => NoticeApiModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$NoticesResponseApiModelToJson(
  _NoticesResponseApiModel instance,
) => <String, dynamic>{
  'server_time': instance.serverTime.toIso8601String(),
  'notices': instance.notices,
};
