import 'package:dio/dio.dart';
import '../storage/session_manager.dart';

/// AuthInterceptor — يضيف user_id تلقائياً في كل request
/// بدلاً من تمرير userId يدوياً في كل service method
/// يقرأ userId من الكاش المحلي (SessionManager)
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // جلب userId من الكاش
    final userId = SessionManager.getUserIdSync();

    if (userId != null) {
      if (options.method == 'GET') {
        if (!options.queryParameters.containsKey('user_id')) {
          options.queryParameters['user_id'] = userId;
        }
      } else if (options.method == 'POST' && options.data is Map) {
        final data = options.data as Map<String, dynamic>;
        if (!data.containsKey('user_id')) {
          data['user_id'] = userId;
        }
      }
    }

    // إضافة headers مشتركة
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // يمكن إضافة معالجة أخطاء مركزية هنا
    // مثلاً: إذا كان status 401 → logout تلقائي
    handler.next(err);
  }
}
