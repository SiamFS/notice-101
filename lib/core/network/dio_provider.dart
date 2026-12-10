import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dio_provider.g.dart';

/// A reserved `.invalid` host: with no mock adapter attached, requests fail
/// instead of reaching a real server by accident.
const kApiBaseUrl = 'https://api.notice101.invalid';

/// Builds the app's Dio client. Pass [adapter] to answer requests without a
/// network, as the mock API does.
Dio createDio({HttpClientAdapter? adapter}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: kApiBaseUrl,
      // Above the mock's 5 s delay, so a real server swapped in later
      // doesn't time out on every call. Our mock adapter ignores these.
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;
  return dio;
}

/// The shared Dio client. `config/dependencies.dart` overrides it to attach
/// the mock API; a real backend would only drop that override.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = createDio();
  ref.onDispose(dio.close);
  return dio;
}
