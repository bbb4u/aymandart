import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage_service.dart';
import 'auth_interceptor.dart';

/// Configured Dio HTTP client with BaseOptions, AuthInterceptor, and LogInterceptor.
class DioClient {
  DioClient({
    required TokenStorageService tokenStorage,
    VoidCallback? onSessionExpired,
  }) {
    final baseOptions = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: const {
        'Accept': 'application/json',
      },
    );

    final logInterceptor = LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: false,
      responseBody: true,
      error: true,
      logPrint: (object) {
        if (kDebugMode) {
          debugPrint(object.toString());
        }
      },
    );

    // Separate client without AuthInterceptor to execute /refresh and retries safely.
    final refreshDio = Dio(baseOptions)..interceptors.add(logInterceptor);

    dio = Dio(baseOptions)
      ..interceptors.addAll([
        AuthInterceptor(
          tokenStorage: tokenStorage,
          refreshDio: refreshDio,
          onSessionExpired: onSessionExpired,
        ),
        logInterceptor,
      ]);
  }

  late final Dio dio;
}
