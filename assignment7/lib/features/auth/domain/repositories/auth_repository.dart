import '../entities/auth_tokens.dart';

/// Contract for authentication operations.
abstract class AuthRepository {
  Future<void> register({
    required String email,
    required String password,
  });

  Future<AuthTokens> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  bool get isLoggedIn;

  String? get currentUserEmail;
}
