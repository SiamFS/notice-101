import 'package:dio/dio.dart';

import '../models/notices_response_api_model.dart';

/// The notices API calls, one method per call. Errors are left as they come
/// (DioException, parsing errors); the repository turns them into Failures.
class NoticesApiClient {
  NoticesApiClient(this._dio);

  final Dio _dio;

  Future<NoticesResponseApiModel> fetchNotices() async {
    final response = await _dio.get<Map<String, dynamic>>('/notices');
    final data = response.data;
    if (data == null) {
      throw const FormatException('GET /notices returned an empty body');
    }
    return NoticesResponseApiModel.fromJson(data);
  }

  Future<void> markRead(String id) async {
    // Encoded so an id containing / ? or # stays one path segment.
    await _dio.post<void>('/notices/${Uri.encodeComponent(id)}/read');
  }

  Future<void> markUnread(String id) async {
    await _dio.post<void>('/notices/${Uri.encodeComponent(id)}/unread');
  }

  Future<void> markAllRead() async {
    await _dio.post<void>('/notices/read-all');
  }
}
