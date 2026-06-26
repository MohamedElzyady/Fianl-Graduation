import '../../core/network/api_client.dart';
import '../../core/storage/session_manager.dart';
import 'api_constants.dart';

/// AuthService — خدمة المصادقة
/// تتعامل مع الـ API للـ Login و Register
/// تستخدم ApiClient المركزي بدلاً من Dio مباشرة
class AuthService {
  static final _api = ApiClient();

  /// تسجيل الدخول — يرجع بيانات المستخدم أو null
  static Future<Map<String, dynamic>?> login(
      String email, String password) async {
    try {
      final response = await _api.post(
        '${ApiConstants.authEndpoint}?action=login',
        data: {
          "email": email,
          "password": password,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        // الـ API يرجع البيانات داخل كائن 'user'
        if (response.data is Map && response.data.containsKey('user')) {
          return response.data['user'];
        }
        return response.data;
      }
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('Login error: $e');
      return null;
    }
  }

  /// إنشاء حساب جديد — يرجع بيانات المستخدم أو null
  static Future<Map<String, dynamic>?> register(
      String name, String email, String password,
      {int avatarImg = 1}) async {
    try {
      final response = await _api.post(
        '${ApiConstants.authEndpoint}?action=register',
        data: {
          "name": name,
          "email": email,
          "password": password,
          "avatarImg": avatarImg,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        // الـ API يرجع البيانات داخل كائن 'user'
        if (response.data is Map && response.data.containsKey('user')) {
          return response.data['user'];
        }
        return response.data;
      }
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('Register error: $e');
      return null;
    }
  }

  /// جلب بيانات المستخدم الحالي من الكاش
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    return SessionManager.getCurrentUser();
  }

  /// تسجيل الخروج
  static Future<void> logout() async {
    await SessionManager.clearSession();
  }
}
