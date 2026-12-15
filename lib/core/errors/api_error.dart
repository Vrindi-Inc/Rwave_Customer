import 'package:customer_app/core/errors/app_exception.dart';
import 'package:dio/dio.dart';

/// Turns a failed API call into an [AppException].
///
/// The API's own `message` is preferred (the server decides the
/// wording, e.g. "This code has expired."). The fallback texts
/// cover cases where the server never answered.
AppException apiError(DioException error) {
  final data = error.response?.data;
  if (data is Map<String, Object?>) {
    final message = data['message'];
    if (message is String && message.isNotEmpty) {
      return AppException(message);
    }
  }
  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout => const AppException(
      'No internet connection. Check it and try again.',
    ),
    _ when error.response?.statusCode == 429 => const AppException(
      'Too many attempts. Please wait a moment and try again.',
    ),
    _ => const AppException('Something went wrong. Please try again.'),
  };
}
