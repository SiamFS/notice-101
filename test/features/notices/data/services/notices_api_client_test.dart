import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/network/dio_provider.dart';
import 'package:notice_101/features/notices/data/services/notices_api_client.dart';

/// Answers 200 to everything and remembers what was asked.
class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString('{}', 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _RecordingAdapter adapter;
  late NoticesApiClient client;

  setUp(() {
    adapter = _RecordingAdapter();
    client = NoticesApiClient(createDio(adapter: adapter));
  });

  test('markRead posts to /notices/{id}/read', () async {
    await client.markRead('n_001');

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.pathSegments, ['notices', 'n_001', 'read']);
  });

  test('an id with / ? or # stays a single path segment', () async {
    await client.markRead('a/b?c#d');

    final request = adapter.requests.single;
    expect(request.uri.pathSegments, ['notices', 'a/b?c#d', 'read']);
    expect(request.uri.query, isEmpty);
  });

  test('markAllRead posts to /notices/read-all', () async {
    await client.markAllRead();

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.uri.pathSegments, ['notices', 'read-all']);
  });
}
