import 'problem_details.dart';

/// Domain-friendly exception produced by [ApiErrorHandler].
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.problemDetails,
    this.isUnauthorized = false,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final ProblemDetails? problemDetails;
  final bool isUnauthorized;
  final bool isNetworkError;

  @override
  String toString() => message;
}
