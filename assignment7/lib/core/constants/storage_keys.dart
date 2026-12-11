/// Keys used with GetStorage and Hive for persisting session and offline data.
abstract final class StorageKeys {
  static const String containerName = 'app_auth_storage';
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userEmail = 'user_email';

  static const String categoriesHiveBox = 'categories_offline_box';
  static const String categoriesDriftDb = 'categories_offline_db';
}
