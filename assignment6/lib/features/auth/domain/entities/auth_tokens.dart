/// Domain entity representing an authenticated token pair.
class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    this.tokenType = 'Bearer',
  });

  final String tokenType;
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
}
