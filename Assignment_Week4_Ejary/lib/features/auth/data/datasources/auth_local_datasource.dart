import '../../../../core/constants/app_assets.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../models/user_model.dart';

/// AuthLocalDataSource handles authentication queries and caching demo users.
abstract class AuthLocalDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(UserModel user, String password);
  Future<void> logout();
  Future<UserModel?> getCachedUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final StorageService _storage;

  AuthLocalDataSourceImpl(this._storage);

  @override
  Future<UserModel> login(String email, String password) async {
    // Quick Demo logins or any valid format password
    if (password.length < 6) {
      throw const AuthException('كلمة المرور يجب أن تكون 6 خانات على الأقل');
    }

    final bool isLandlord =
        email.toLowerCase().contains('landlord') || email.contains('malek');

    final user = UserModel(
      id: isLandlord ? 'usr-landlord-01' : 'usr-tenant-01',
      fullName: isLandlord ? 'المهندس خالد السبيعي' : 'أيمن محمد الشهري',
      email: email,
      phone: isLandlord ? '+966551122334' : '+966509988776',
      nationalId: isLandlord ? '1087654321' : '1098765432',
      role: isLandlord ? UserRole.landlord : UserRole.tenant,
      avatarUrl: isLandlord ? AppAssets.avatarLandlord2 : AppAssets.avatarUser,
    );

    await _storage.saveAuthToken('ejary_jwt_token_sample_${user.id}');
    await _storage.saveUserData(user.toJson());
    return user;
  }

  @override
  Future<UserModel> register(UserModel user, String password) async {
    await _storage.saveAuthToken('ejary_jwt_token_sample_${user.id}');
    await _storage.saveUserData(user.toJson());
    return user;
  }

  @override
  Future<void> logout() async {
    await _storage.clearAuth();
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final data = _storage.getUserData();
    if (data != null) {
      return UserModel.fromJson(data);
    }
    return null;
  }
}
