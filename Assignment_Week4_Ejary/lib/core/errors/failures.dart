/// Failure represents domain-level error conditions.
abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server connection failed']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local cache operation failed']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication credentials invalid']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
