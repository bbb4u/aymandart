import 'package:dio/dio.dart';
import 'package:flutter_categories_clean_app/core/errors/api_error_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiErrorHandler', () {
    test('extracts validation errors from HttpValidationProblemDetails', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/register'),
        type: DioExceptionType.badResponse,
        response: Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/register'),
          statusCode: 400,
          data: <String, dynamic>{
            'type': 'https://tools.ietf.org/html/rfc9110#section-15.5.1',
            'title': 'One or more validation errors occurred.',
            'status': 400,
            'errors': <String, dynamic>{
              'DuplicateUserName': <String>[
                "Username 'user@example.com' is already taken.",
              ],
            },
          },
        ),
      );

      final result = ApiErrorHandler.handle(dioException);

      expect(result.statusCode, 400);
      expect(
        result.message,
        "Username 'user@example.com' is already taken.",
      );
      expect(result.problemDetails?.errors['DuplicateUserName'], isNotEmpty);
    });

    test('handles 401 unauthorized response cleanly', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/login'),
        type: DioExceptionType.badResponse,
        response: Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/login'),
          statusCode: 401,
          data: <String, dynamic>{
            'title': 'Unauthorized',
            'status': 401,
            'detail': 'Failed',
          },
        ),
      );

      final result = ApiErrorHandler.handle(dioException);

      expect(result.statusCode, 401);
      expect(result.isUnauthorized, isTrue);
      expect(result.message, 'Failed');
    });

    test('handles connectionTimeout with network flag', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/api/Categories'),
        type: DioExceptionType.connectionTimeout,
      );

      final result = ApiErrorHandler.handle(dioException);

      expect(result.isNetworkError, isTrue);
      expect(result.message, isNotEmpty);
    });
  });
}
