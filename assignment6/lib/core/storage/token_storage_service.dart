import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../constants/storage_keys.dart';

/// Persistent local storage service for authentication tokens and user email.
class TokenStorageService extends GetxService {
  TokenStorageService([GetStorage? storage])
      : _storage = storage ?? GetStorage(StorageKeys.containerName);

  final GetStorage _storage;

  /// Initializes the GetStorage container before reading or writing values.
  static Future<void> initStorage() async {
    await GetStorage.init(StorageKeys.containerName);
  }

  String? get accessToken => _readNonEmpty(StorageKeys.accessToken);

  String? get refreshToken => _readNonEmpty(StorageKeys.refreshToken);

  String? get userEmail => _readNonEmpty(StorageKeys.userEmail);

  bool get hasAccessToken => accessToken != null;

  bool get hasRefreshToken => refreshToken != null;

  /// Saves a full authenticated session after login.
  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String userEmail,
  }) async {
    await Future.wait([
      _storage.write(StorageKeys.accessToken, accessToken),
      _storage.write(StorageKeys.refreshToken, refreshToken),
      _storage.write(StorageKeys.userEmail, userEmail.trim()),
    ]);
  }

  /// Updates tokens after a successful refresh-token exchange.
  Future<void> updateTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(StorageKeys.accessToken, accessToken),
      _storage.write(StorageKeys.refreshToken, refreshToken),
    ]);
  }

  /// Clears all persisted authentication data on logout or unrecoverable 401.
  Future<void> clearSession() async {
    await Future.wait([
      _storage.remove(StorageKeys.accessToken),
      _storage.remove(StorageKeys.refreshToken),
      _storage.remove(StorageKeys.userEmail),
    ]);
  }

  String? _readNonEmpty(String key) {
    final value = _storage.read<String>(key);
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
