import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';

/// AuthGuard — حماية الـ routes المحمية
/// يلف أي شاشة تحتاج مصادقة
/// إذا المستخدم مش مسجل → يوجهه لـ Login
class AuthGuard extends StatelessWidget {
  final Widget child;
  const AuthGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // إذا المستخدم عمل Logout أو الجلسة انتهت
        if (state is AuthUnauthenticated) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          // إذا المستخدم مصادق → اعرض الشاشة
          if (state is AuthAuthenticated) {
            return child;
          }

          // إذا جاري التحميل → اعرض loading
          if (state is AuthLoading || state is AuthInitial) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // غير ذلك → شاشة فارغة (سيتم التوجيه من الـ listener)
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
