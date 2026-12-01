import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'order_dto.dart';

/// The mock server. Android emulator: --dart-define=API_URL=http://10.0.2.2:8080
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080');

/// One configured Dio for the whole app (session 24, "Setup").
Dio buildDio({String baseUrl = apiUrl, String appVersion = '1.0.0'}) {
  final dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    headers: {'X-App-Version': appVersion},
  ));
  if (kDebugMode) dio.interceptors.add(LogInterceptor(responseBody: false));
  return dio;
}

/// A thin API class: HTTP in, DTOs out. No business logic.
class OrdersApi {
  OrdersApi(this._dio);
  final Dio _dio;

  Future<PageDto> orders({int page = 1, String? query, CancelToken? cancel}) async {
    final res = await _dio.get<Json>('/v1/orders',
        queryParameters: {'page': page, 'q': ?query}, cancelToken: cancel);
    return PageDto.fromJson(res.data!);
  }

  Future<void> setFavourite(String id, {required bool favourite}) =>
      _dio.post<void>('/v1/orders/$id/favourite', data: {'favourite': favourite});

  Future<void> cancel(String id) => _dio.post<void>('/v1/orders/$id/cancel');
}
