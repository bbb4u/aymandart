import '../entities/user_entity.dart';

/// AuthRepository defines authentication operations in Ejary domain.
abstract class AuthRepository {
  Future<UserEntity> login({
    required String email,
    required String password,
  });

  Future<UserEntity> register({
    required String fullName,
    required String email,
    required String phone,
    required String nationalId,
    required String password,
    required UserRole role,
  });

  Future<void> logout();

  Future<UserEntity?> getCurrentUser();
}
