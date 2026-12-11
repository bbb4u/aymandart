import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'problem_details.dart';

/// Converts [DioException] and ASP.NET Core [ProblemDetails] payloads into [ApiException].
abstract final class ApiErrorHandler {
  static ApiException handle(Object error) {
    if (error is ApiException) {
      return error;
    }

    if (error is DioException) {
      return _fromDioException(error);
    }

    return ApiException(
      message: 'حدث خطأ غير متوقع: ${error.toString()}',
    );
  }

  static ApiException _fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'انتهت مهلة الاتصال بالخادم، يرجى المحاولة مرة أخرى.',
          isNetworkError: true,
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'تعذر الاتصال بالخادم، تحقق من اتصالك بالإنترنت.',
          isNetworkError: true,
        );

      case DioExceptionType.cancel:
        return const ApiException(
          message: 'تم إلغاء الطلب.',
        );

      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'فشل التحقق من شهادة الأمان الخاصة بالخادم.',
          isNetworkError: true,
        );

      case DioExceptionType.badResponse:
        return _fromBadResponse(error.response);

      case DioExceptionType.unknown:
        return const ApiException(
          message: 'حدث خطأ في الشبكة، يرجى المحاولة مجدداً.',
          isNetworkError: true,
        );
    }
  }

  static ApiException _fromBadResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    ProblemDetails? problemDetails;
    String? extractedMessage;

    if (data is Map<String, dynamic>) {
      problemDetails = ProblemDetails.fromJson(data);
      extractedMessage = problemDetails.primaryMessage ??
          _extractGenericMapMessage(data);
    } else if (data is Map) {
      final normalized = data.map((k, v) => MapEntry(k.toString(), v));
      problemDetails = ProblemDetails.fromJson(normalized);
      extractedMessage = problemDetails.primaryMessage ??
          _extractGenericMapMessage(normalized);
    } else if (data is String && data.trim().isNotEmpty) {
      extractedMessage = data.trim();
    }

    final resolvedStatus = problemDetails?.status ?? statusCode;
    final fallbackMessage = _defaultMessageForStatus(resolvedStatus);

    return ApiException(
      message: (extractedMessage != null && extractedMessage.isNotEmpty)
          ? extractedMessage
          : fallbackMessage,
      statusCode: resolvedStatus,
      problemDetails: problemDetails,
      isUnauthorized: resolvedStatus == 401,
    );
  }

  static String? _extractGenericMapMessage(Map<String, dynamic> map) {
    for (final key in const ['message', 'error', 'error_description']) {
      final value = map[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  static String _defaultMessageForStatus(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'البيانات المدخلة غير صالحة، يرجى التحقق والمحاولة مرة أخرى.';
      case 401:
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة، أو انتهت الجلسة.';
      case 403:
        return 'ليست لديك صلاحية لتنفيذ هذا الإجراء.';
      case 404:
        return 'العنصر المطلوب غير موجود.';
      case 409:
        return 'يوجد تعارض مع بيانات مسجلة مسبقاً.';
      case 422:
        return 'تعذر معالجة البيانات المرسلة.';
      case 500:
      case 502:
      case 503:
        return 'حدث خطأ داخلي في الخادم، يرجى المحاولة لاحقاً.';
      default:
        return 'فشل الطلب برمز الحالة (${statusCode ?? 'غير معروف'}).';
    }
  }
}
