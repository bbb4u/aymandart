import 'dart:math';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../models/user_model.dart';

/// AuthRepositoryImpl coordinates between domain authentication calls and AuthLocalDataSource.
class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    return _dataSource.login(email, password);
  }

  @override
  Future<UserEntity> register({
    required String fullName,
    required String email,
    required String phone,
    required String nationalId,
    required String password,
    required UserRole role,
  }) async {
    final newId = 'usr-${1000 + Random().nextInt(9000)}';
    final userModel = UserModel(
      id: newId,
      fullName: fullName,
      email: email,
      phone: phone,
      nationalId: nationalId,
      role: role,
    );
    return _dataSource.register(userModel, password);
  }

  @override
  Future<void> logout() async {
    await _dataSource.logout();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    return _dataSource.getCachedUser();
  }
}
