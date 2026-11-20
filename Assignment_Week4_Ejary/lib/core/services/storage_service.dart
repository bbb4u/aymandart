import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// StorageService is a permanent GetxService wrapping GetStorage for offline persistence.
class StorageService extends GetxService {
  late final GetStorage _box;

  static const String keyLanguage = 'app_language_code';
  static const String keyThemeMode = 'app_theme_mode';
  static const String keyIsOnboarded = 'app_is_onboarded';
  static const String keyAuthToken = 'app_auth_token';
  static const String keyUserData = 'app_user_data';
  static const String keyFavorites = 'app_favorite_ids';
  static const String keyContracts = 'app_user_contracts';

  Future<StorageService> init() async {
    await GetStorage.init();
    _box = GetStorage();
    return this;
  }

  // Language
  String getLanguageCode() {
    return _box.read<String>(keyLanguage) ?? 'ar';
  }

  Future<void> saveLanguageCode(String code) async {
    await _box.write(keyLanguage, code);
  }

  // Theme
  ThemeMode getThemeMode() {
    final isDark = _box.read<bool>(keyThemeMode);
    if (isDark == null) return ThemeMode.system;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  bool isDarkMode() {
    return _box.read<bool>(keyThemeMode) ?? false;
  }

  Future<void> saveThemeMode(bool isDark) async {
    await _box.write(keyThemeMode, isDark);
  }

  // Onboarding
  bool isOnboarded() {
    return _box.read<bool>(keyIsOnboarded) ?? false;
  }

  Future<void> setOnboarded(bool value) async {
    await _box.write(keyIsOnboarded, value);
  }

  // Auth & Session
  String? getAuthToken() {
    return _box.read<String>(keyAuthToken);
  }

  Future<void> saveAuthToken(String token) async {
    await _box.write(keyAuthToken, token);
  }

  Map<String, dynamic>? getUserData() {
    final raw = _box.read(keyUserData);
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return null;
  }

  Future<void> saveUserData(Map<String, dynamic> data) async {
    await _box.write(keyUserData, data);
  }

  Future<void> clearAuth() async {
    await _box.remove(keyAuthToken);
    await _box.remove(keyUserData);
  }

  // Favorites
  List<String> getFavoriteIds() {
    final list = _box.read<List>(keyFavorites);
    if (list == null) return [];
    return List<String>.from(list);
  }

  Future<void> saveFavoriteIds(List<String> ids) async {
    await _box.write(keyFavorites, ids);
  }

  // Contracts
  List<Map<String, dynamic>> getSavedContracts() {
    final list = _box.read<List>(keyContracts);
    if (list == null) return [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> saveContracts(List<Map<String, dynamic>> contracts) async {
    await _box.write(keyContracts, contracts);
  }
}
