import 'package:dio/dio.dart';
import '../errors/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final data = err.response?.data;
    String message;

    if (data is Map && data['message'] is String) {
      message = data['message'] as String;
    } else if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout) {
      message = 'Cannot reach the server. Check your connection.';
    } else {
      message = 'Something went wrong. Please try again.';
    }

    handler.next(err.copyWith(error: ApiException(message)));
  }
}