import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;

import '../constants/api_constants.dart';
import '../routes/app_routes.dart';
import '../storage/token_storage_service.dart';

/// Injects Bearer tokens on protected requests and transparently refreshes
/// expired tokens when receiving HTTP 401 responses.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorageService tokenStorage,
    required Dio refreshDio,
    VoidCallback? onSessionExpired,
  })  : _tokenStorage = tokenStorage,
        _refreshDio = refreshDio,
        _onSessionExpired = onSessionExpired;

  final TokenStorageService _tokenStorage;
  final Dio _refreshDio;
  final VoidCallback? _onSessionExpired;

  Completer<String?>? _refreshCompleter;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final skipAuth = options.extra['skipAuth'] == true ||
        ApiConstants.publicAuthPaths.contains(options.path);

    if (!skipAuth) {
      final token = _tokenStorage.accessToken;
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestOptions = err.requestOptions;
    final isPublicAuthPath =
        ApiConstants.publicAuthPaths.contains(requestOptions.path);
    final alreadyRetried = requestOptions.extra['_retried'] == true;

    if (statusCode != 401 || isPublicAuthPath || alreadyRetried) {
      handler.next(err);
      return;
    }

    final newAccessToken = await _refreshAccessToken();
    if (newAccessToken == null) {
      await _handleSessionExpired();
      handler.next(err);
      return;
    }

    try {
      requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      requestOptions.extra['_retried'] = true;

      final retryResponse = await _refreshDio.fetch<dynamic>(requestOptions);
      handler.resolve(retryResponse);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _handleSessionExpired();
      }
      handler.next(retryError);
    }
  }

  Future<String?> _refreshAccessToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final refreshToken = _tokenStorage.refreshToken;
    if (refreshToken == null) {
      return null;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiConstants.refresh,
        data: <String, dynamic>{'refreshToken': refreshToken},
      );

      final data = response.data;
      final newAccessToken = data?['accessToken'] as String?;
      final newRefreshToken = data?['refreshToken'] as String?;

      if (newAccessToken != null &&
          newAccessToken.isNotEmpty &&
          newRefreshToken != null &&
          newRefreshToken.isNotEmpty) {
        await _tokenStorage.updateTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
        );
        completer.complete(newAccessToken);
        return newAccessToken;
      }

      completer.complete(null);
      return null;
    } catch (_) {
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _handleSessionExpired() async {
    await _tokenStorage.clearSession();
    if (_onSessionExpired != null) {
      _onSessionExpired();
      return;
    }

    if (Get.currentRoute != AppRoutes.login) {
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
