// ignore: dangling_library_doc_comments
/// Auth States — حالات المصادقة المختلفة
// ignore: dangling_library_doc_comments
/// تُستخدم مع AuthCubit لإدارة حالة المستخدم

/// الحالة الأساسية
abstract class AuthState {}

/// الحالة الأولية — عند بداية التطبيق
class AuthInitial extends AuthState {}

/// جاري التحميل — أثناء Login/Register/Check
class AuthLoading extends AuthState {}

/// مصادق — المستخدم مسجل دخول بنجاح
class AuthAuthenticated extends AuthState {
  final Map<String, dynamic> user;
  AuthAuthenticated(this.user);
}

/// غير مصادق — لا يوجد مستخدم مسجل
class AuthUnauthenticated extends AuthState {}

/// خطأ — حدث خطأ أثناء المصادقة
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
