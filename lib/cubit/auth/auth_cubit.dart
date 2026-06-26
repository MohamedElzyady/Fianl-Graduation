import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/storage/session_manager.dart';
import '../../services/auth_service.dart';
import 'auth_state.dart';

/// AuthCubit — يدير كل عمليات المصادقة
/// Login, Register, Logout, Auto Login
/// يتم توفيره في أعلى شجرة الـ Widget عبر BlocProvider
class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  /// فحص حالة المصادقة — يُستدعى في Splash Screen
  /// يتحقق من وجود userId محفوظ في SharedPreferences
  /// إذا موجود → AuthAuthenticated (Auto Login)
  /// إذا مش موجود → AuthUnauthenticated
  Future<void> checkAuthStatus() async {
    emit(AuthLoading());

    try {
      final isLoggedIn = await SessionManager.isLoggedIn();

      if (isLoggedIn) {
        // جلب بيانات المستخدم المحفوظة
        final user = await SessionManager.getCurrentUser();
        if (user != null) {
          emit(AuthAuthenticated(user));
          return;
        }
      }

      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  /// تسجيل الدخول
  Future<void> login(String email, String password) async {
    emit(AuthLoading());

    try {
      final userData = await AuthService.login(email, password);

      if (userData != null) {
        // حفظ الجلسة في SessionManager
        await SessionManager.saveSession(userData);
        emit(AuthAuthenticated(userData));
      } else {
        emit(AuthError('البريد الإلكتروني أو كلمة المرور غير صحيحة'));
      }
    } catch (e) {
      emit(AuthError('حدث خطأ في الاتصال. حاول مرة أخرى.'));
    }
  }

  /// إنشاء حساب جديد
  Future<void> register(String name, String email, String password) async {
    emit(AuthLoading());

    try {
      final userData = await AuthService.register(name, email, password);

      if (userData != null) {
        // حفظ الجلسة في SessionManager
        await SessionManager.saveSession(userData);
        emit(AuthAuthenticated(userData));
      } else {
        emit(AuthError('حدث خطأ أثناء التسجيل. حاول مرة أخرى.'));
      }
    } catch (e) {
      emit(AuthError('حدث خطأ في الاتصال. حاول مرة أخرى.'));
    }
  }

  /// تسجيل الخروج — مسح الجلسة والعودة لشاشة Login
  Future<void> logout() async {
    await SessionManager.clearSession();
    emit(AuthUnauthenticated());
  }

  /// جلب بيانات المستخدم الحالي
  Map<String, dynamic>? get currentUser {
    if (state is AuthAuthenticated) {
      return (state as AuthAuthenticated).user;
    }
    return null;
  }

  /// جلب userId الحالي
  int? get currentUserId {
    final user = currentUser;
    return user?['id'] as int?;
  }
}
