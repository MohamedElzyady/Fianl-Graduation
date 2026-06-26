import 'package:shared_preferences/shared_preferences.dart';

/// SessionManager — مسؤول عن تخزين واسترجاع بيانات جلسة المستخدم
/// يستخدم SharedPreferences لحفظ userId وبيانات المستخدم
/// يُستخدم في Auto Login والتحقق من حالة المصادقة
class SessionManager {
  // مفاتيح التخزين
  static const String _keyUserId = 'session_user_id';
  static const String _keyUserName = 'session_user_name';
  static const String _keyUserEmail = 'session_user_email';
  static const String _keyUserRole = 'session_user_role';
  static const String _keyUserAvatar = 'session_user_avatar';

  // كاش داخلي لتجنب قراءة SharedPreferences في كل مرة
  static int? _cachedUserId;
  static Map<String, dynamic>? _cachedUser;

  /// حفظ بيانات الجلسة بعد Login أو Register
  static Future<void> saveSession(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();

    // حفظ userId (بعض الـ APIs تستخدم id وبعضها user_id)
    final rawId = userData['id'] ?? userData['user_id'];
    final userId = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '') ?? 0;
    await prefs.setInt(_keyUserId, userId);

    // حفظ باقي البيانات
    await prefs.setString(_keyUserName, userData['name'] ?? '');
    await prefs.setString(_keyUserEmail, userData['email'] ?? '');
    await prefs.setString(_keyUserRole, userData['role'] ?? 'user');

    final avatar = userData['avatarImg'] is int
        ? userData['avatarImg']
        : int.tryParse(userData['avatarImg']?.toString() ?? '1') ?? 1;
    await prefs.setInt(_keyUserAvatar, avatar);

    // تحديث الكاش
    _cachedUserId = userId;
    _cachedUser = {
      'id': userId,
      'name': userData['name'] ?? '',
      'email': userData['email'] ?? '',
      'role': userData['role'] ?? 'user',
      'avatarImg': avatar,
    };
  }

  /// فحص وجود جلسة محفوظة (Auto Login check)
  static Future<bool> isLoggedIn() async {
    if (_cachedUserId != null) return true;
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyUserId);
  }

  /// جلب userId المحفوظ
  static Future<int?> getUserId() async {
    if (_cachedUserId != null) return _cachedUserId;
    final prefs = await SharedPreferences.getInstance();
    _cachedUserId = prefs.getInt(_keyUserId);
    return _cachedUserId;
  }

  /// جلب userId من الكاش مباشرة (للاستخدام في Interceptor)
  static int? getUserIdSync() => _cachedUserId;

  /// جلب بيانات المستخدم الحالي
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    if (_cachedUser != null) return _cachedUser;

    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_keyUserId);
    if (id == null) return null;

    _cachedUser = {
      'id': id,
      'name': prefs.getString(_keyUserName) ?? '',
      'email': prefs.getString(_keyUserEmail) ?? '',
      'role': prefs.getString(_keyUserRole) ?? 'user',
      'avatarImg': prefs.getInt(_keyUserAvatar) ?? 1,
    };
    _cachedUserId = id;
    return _cachedUser;
  }

  /// مسح الجلسة عند Logout
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserRole);
    await prefs.remove(_keyUserAvatar);

    // مسح الكاش
    _cachedUserId = null;
    _cachedUser = null;
  }

  /// تحميل الكاش عند بداية التطبيق (يُستدعى في main)
  static Future<void> init() async {
    await getCurrentUser();
  }
}
