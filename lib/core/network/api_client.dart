import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'auth_interceptor.dart';

/// ApiClient — Dio singleton مركزي لكل الـ API calls
/// يحتوي على AuthInterceptor لإضافة user_id تلقائياً
/// و LogInterceptor لطباعة الـ requests في debug mode
class ApiClient {
  // Singleton pattern — instance واحد لكل التطبيق
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio dio;

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        // زيادة الـ timeout لتجنب مشاكل الاتصال البطيء
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        // إضافة headers افتراضية
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // إضافة interceptor المصادقة — يضيف user_id تلقائياً
    dio.interceptors.add(AuthInterceptor());

    // إضافة interceptor الطباعة في debug mode فقط
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ));
    }
  }

  /// GET request
  Future<Response> get(String url, {Map<String, dynamic>? queryParameters}) {
    return dio.get(url, queryParameters: queryParameters);
  }

  /// POST request
  Future<Response> post(String url, {dynamic data}) {
    return dio.post(url, data: data);
  }

  /// PUT request
  Future<Response> put(String url, {dynamic data}) {
    return dio.put(url, data: data);
  }

  /// DELETE request
  Future<Response> delete(String url, {dynamic data}) {
    return dio.delete(url, data: data);
  }
}
