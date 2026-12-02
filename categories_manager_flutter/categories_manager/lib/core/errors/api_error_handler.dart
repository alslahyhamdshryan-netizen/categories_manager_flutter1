import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String message(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final title = data['title']?.toString();
        final detail = data['detail']?.toString();
        final msg = data['message']?.toString();
        final errors = data['errors'];
        if (detail != null && detail.isNotEmpty) return detail;
        if (msg != null && msg.isNotEmpty) return msg;
        if (errors is Map && errors.isNotEmpty) {
          return errors.values.expand((v) => v is List ? v : [v]).join('\n');
        }
        if (title != null && title.isNotEmpty) return title;
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'انتهت مهلة الاتصال بالخادم';
        case DioExceptionType.connectionError:
          return 'تعذر الاتصال بالإنترنت أو بالخادم';
        case DioExceptionType.badResponse:
          return 'حدث خطأ من الخادم (${error.response?.statusCode ?? ''})';
        default:
          return error.message ?? 'حدث خطأ غير متوقع';
      }
    }
    return error.toString();
  }
}
