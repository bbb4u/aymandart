/// API endpoints and HTTP client configuration constants.
abstract final class ApiConstants {
  static const String baseUrl = 'http://testapi13.runasp.net';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  // Auth endpoints (ASP.NET Core Identity API)
  static const String register = '/register';
  static const String login = '/login';
  static const String refresh = '/refresh';

  // Categories endpoints
  static const String categories = '/api/Categories';
  static String categoryById(int id) => '/api/Categories/$id';

  static const Set<String> publicAuthPaths = {
    register,
    login,
    refresh,
  };
}
