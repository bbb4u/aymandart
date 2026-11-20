/// Custom data source exceptions.
class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server exception']);
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache exception']);
}

class AuthException implements Exception {
  final String message;
  const AuthException([this.message = 'Invalid auth exception']);
}
