import '../../utils/responsive_utils.dart';
import 'widgets/custom_buttom.dart';
import 'widgets/custom_header.dart';
import 'widgets/custom_snackbar.dart';
import 'widgets/custom_textfield.dart';
import 'colors.dart';
import 'custom_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isTrue = true;
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
  final _formKey = GlobalKey<FormState>();

  /// تسجيل الدخول باستخدام AuthCubit
  Future<void> logIn() async {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(email.text.trim(), password.text.trim());
    }
  }

  Future signInWithGoogle() async {
    // Simulate network request
    await Future.delayed(const Duration(seconds: 1));
  }

  Future<void> forgetPass() async {
    if (email.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(customSnackBar('please input your email.'));
      return;
    }
    if (!email.text.endsWith("@gmail.com")) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(customSnackBar('Please enter a valid @gmail.com address'));
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(customSnackBar('Check your email for reset instructions.'));
  }

  @override
  Widget build(BuildContext context) {
    final padding = context.basePadding;
    final topGap = context.authTopSpacing;
    final sectionGap = context.sectionGap;
    final maxWidth = context.maxContentWidth;

    return Scaffold(
      backgroundColor: Colors.white,
      // الاستماع لحالة AuthCubit للتوجيه أو عرض أخطاء
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            // ✅ تسجيل دخول ناجح → التوجه للصفحة الرئيسية
            Navigator.pushReplacementNamed(context, '/step1');
          } else if (state is AuthError) {
            // ❌ خطأ → عرض رسالة
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(customSnackBar(state.message));
          }
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.all(padding),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Gap(topGap),
                            const CustomHeader(),
                            Gap(sectionGap),
                            Form(
                              autovalidateMode: AutovalidateMode.disabled,
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  CustomTextfield(
                                    validatorr: (value) {
                                      if (value == null ||
                                          !value.contains("@")) {
                                        return 'البريد الإلكتروني غير صالح';
                                      }
                                      return null;
                                    },
                                    type: email,
                                    hintText: 'Enter Your Email',
                                  ),
                                  Gap(sectionGap * 0.5),
                                  CustomTextfield(
                                    validatorr: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'كلمة المرور مطلوبة';
                                      }
                                      return null;
                                    },
                                    type: password,
                                    ispassword: isTrue,
                                    icons: InkWell(
                                      onTap: () {
                                        setState(() {
                                          isTrue = !isTrue;
                                        });
                                      },
                                      child: isTrue
                                          ? const Icon(Icons.visibility_off)
                                          : Icon(
                                              Icons.visibility,
                                              color: AppColors.primary,
                                            ),
                                    ),
                                    hintText: 'Enter Your password',
                                  ),
                                  Gap(sectionGap * 0.25),
                                ],
                              ),
                            ),
                            Gap(sectionGap),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // زر Login — يستمع لحالة التحميل
                                BlocBuilder<AuthCubit, AuthState>(
                                  builder: (context, state) {
                                    final isLoading = state is AuthLoading;
                                    return GestureDetector(
                                      onTap: isLoading ? null : logIn,
                                      child: CustomButtom(
                                        text: isLoading
                                            ? const CupertinoActivityIndicator(
                                                color: Colors.white,
                                              )
                                            : CustomText(
                                                text: 'Login',
                                                color: Colors.white,
                                                size: 18,
                                                weight: FontWeight.bold,
                                                fontFamily: 'RobotoSlab',
                                              ),
                                      ),
                                    );
                                  },
                                ),
                                Gap(sectionGap),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    CustomText(
                                      text: 'Dont have an account?',
                                      fontFamily: 'RobotoSlab',
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.pushReplacementNamed(
                                          context,
                                          '/register',
                                        );
                                      },
                                      child: CustomText(
                                        text: ' Register',
                                        weight: FontWeight.w600,
                                        color: AppColors.primary,
                                        fontFamily: 'RobotoSlab',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
