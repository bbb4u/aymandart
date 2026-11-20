import 'package:get/get.dart';
import '../../features/auth/data/models/user_model.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import 'storage_service.dart';

/// AuthService is a permanent GetxService holding the global authentication state.
class AuthService extends GetxService {
  final StorageService _storage;

  AuthService(this._storage);

  final Rx<UserEntity?> _currentUser = Rx<UserEntity?>(null);
  UserEntity? get currentUser => _currentUser.value;

  final RxBool _isLoggedIn = false.obs;
  bool get isLoggedIn => _isLoggedIn.value;

  Future<AuthService> init() async {
    final token = _storage.getAuthToken();
    final userData = _storage.getUserData();

    if (token != null && userData != null) {
      _currentUser.value = UserModel.fromJson(userData);
      _isLoggedIn.value = true;
    }
    return this;
  }

  Future<void> setSession(UserEntity user, String token) async {
    final model = UserModel.fromEntity(user);
    await _storage.saveAuthToken(token);
    await _storage.saveUserData(model.toJson());
    _currentUser.value = user;
    _isLoggedIn.value = true;
  }

  Future<void> logout() async {
    await _storage.clearAuth();
    _currentUser.value = null;
    _isLoggedIn.value = false;
  }
}
