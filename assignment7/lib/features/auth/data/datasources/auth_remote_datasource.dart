import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/auth_tokens_model.dart';

/// Remote data source communicating with ASP.NET Core Identity endpoints.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _dio.post<void>(
      ApiConstants.register,
      data: <String, dynamic>{
        'email': email.trim(),
        'password': password,
      },
      options: Options(extra: const {'skipAuth': true}),
    );
  }

  Future<AuthTokensModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: <String, dynamic>{
        'email': email.trim(),
        'password': password,
      },
      options: Options(extra: const {'skipAuth': true}),
    );

    final data = response.data;
    if (data == null) {
      throw const FormatException('لم يُرجع الخادم بيانات تسجيل الدخول.');
    }

    return AuthTokensModel.fromJson(data);
  }
}
