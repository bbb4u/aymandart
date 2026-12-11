import '../../domain/entities/auth_tokens.dart';

/// Data model mapping ASP.NET Core Identity [AccessTokenResponse].
class AuthTokensModel extends AuthTokens {
  const AuthTokensModel({
    required super.accessToken,
    required super.refreshToken,
    required super.expiresIn,
    super.tokenType,
  });

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    final accessToken = (json['accessToken'] as String?) ?? '';
    final refreshToken = (json['refreshToken'] as String?) ?? '';

    if (accessToken.isEmpty || refreshToken.isEmpty) {
      throw const FormatException('استجابة المصادقة لا تحتوي على رموز صالحة.');
    }

    return AuthTokensModel(
      tokenType: (json['tokenType'] as String?) ?? 'Bearer',
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 3600,
    );
  }
}
