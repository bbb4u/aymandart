import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../domain/entities/auth_tokens.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implementation of [AuthRepository] coordinating remote API calls and local token persistence.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required TokenStorageService tokenStorage,
  })  : _remoteDataSource = remoteDataSource,
        _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorageService _tokenStorage;

  @override
  bool get isLoggedIn => _tokenStorage.hasAccessToken;

  @override
  String? get currentUserEmail => _tokenStorage.userEmail;

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    try {
      await _remoteDataSource.register(email: email, password: password);
    } catch (error) {
      throw ApiErrorHandler.handle(error);
    }
  }

  @override
  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    try {
      final tokens = await _remoteDataSource.login(
        email: email,
        password: password,
      );

      await _tokenStorage.saveSession(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        userEmail: email.trim(),
      );

      return tokens;
    } catch (error) {
      throw ApiErrorHandler.handle(error);
    }
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clearSession();
  }
}
