import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String parse(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'انتهت مهلة الاتصال، حاول مرة أخرى';
        case DioExceptionType.connectionError:
          return 'تعذر الاتصال بالسيرفر، تحقق من الإنترنت';
        case DioExceptionType.cancel:
          return 'تم إلغاء الطلب';
        default:
          break;
      }

      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final messages = <String>[];
          errors.forEach((_, value) {
            if (value is List) {
              messages.addAll(value.map((e) => e.toString()));
            } else {
              messages.add(value.toString());
            }
          });
          return messages.join('\n');
        }
        final detail = data['detail'] ?? data['title'];
        if (detail != null) return detail.toString();
      }

      switch (error.response?.statusCode) {
        case 401:
          return 'غير مصرح، سجّل الدخول من جديد';
        case 404:
          return 'العنصر غير موجود';
        case 500:
          return 'خطأ في السيرفر';
      }
    }
    return 'حدث خطأ غير متوقع';
  }
}