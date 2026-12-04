import 'package:dio/dio.dart';

import '../models/app_failure.dart';

class NetworkErrors {
  static AppFailure describe(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const AppFailure(
          'الاتصال أخد وقتًا أطول من المتوقع. أعد المحاولة.',
          kind: FailureKind.timeout,
        );
      case DioExceptionType.connectionError:
        return const AppFailure(
          'تعذر الوصول إلى خدمة Genia. تحقق من الإنترنت وإعداد Genia.',
          kind: FailureKind.connection,
        );
      case DioExceptionType.badCertificate:
        return const AppFailure(
          'تعذر التحقق من شهادة أمان خدمة Genia. راجع إعداد Genia.',
        );
      case DioExceptionType.cancel:
        return const AppFailure('تم إلغاء الطلب.', kind: FailureKind.cancelled);
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        final data = error.response?.data;
        final serverMessage = data is Map && data['error'] is String
            ? data['error'] as String
            : null;
        if (status != null && status >= 500) {
          return AppFailure(
            'حصلت مشكلة في خدمة Genia. ${serverMessage ?? 'حاول مرة أخرى لاحقًا.'}',
            kind: FailureKind.server,
            statusCode: status,
          );
        }
        return AppFailure(
          serverMessage ?? 'تعذر إتمام الطلب. راجع المدخلات وأعد المحاولة.',
          kind: status == 401 || status == 403
              ? FailureKind.session
              : FailureKind.validation,
          statusCode: status,
        );
      case DioExceptionType.unknown:
        return const AppFailure(
          'تعذر الاتصال بخدمة Genia. تحقق من الشبكة وأعد المحاولة.',
          kind: FailureKind.connection,
        );
    }
  }
}
