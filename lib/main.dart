import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/storage/session_manager.dart';
import 'core/router/auth_guard.dart';
import 'cubit/auth/auth_cubit.dart';
// Auth Flow
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/doctor/audio_call.dart';
import 'screens/doctor/book_appointment.dart';
import 'screens/doctor/chat_list.dart';
import 'screens/doctor/chat_screen.dart';
// Doctor Flow
import 'screens/doctor/doctor_shell.dart';
import 'screens/doctor/doctor_list.dart';
import 'screens/doctor/doctor_profile.dart';
import 'screens/doctor/smart_assistant.dart';
// 5-Step Flow
import 'screens/steps/step1_welcome.dart';
import 'screens/steps/step2_organ_symptoms.dart';
import 'screens/steps/step2_symptoms.dart';
import 'screens/steps/step3_conditions.dart';
import 'screens/steps/step4_result.dart';
import 'screens/steps/step5_details.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تحميل كاش الجلسة عند بداية التطبيق
  await SessionManager.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthCubit(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Stomach Support',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/step1': (context) => const AuthGuard(child: Step1Welcome()),
          '/step2': (context) => const AuthGuard(child: Step2Symptoms()),
          '/step2_organ_symptoms': (context) => AuthGuard(
                child: Step2OrganSymptoms(
                  arguments:
                      ModalRoute.of(context)?.settings.arguments
                          as Map<String, dynamic>?,
                ),
              ),
          '/step3': (context) => const AuthGuard(child: Step3Conditions()),
          '/step4': (context) => const AuthGuard(child: Step4Result()),
          '/step5': (context) => const AuthGuard(child: Step5Details()),
          '/doctor': (context) => const AuthGuard(child: DoctorShell()),
          '/doctor/assistant': (context) =>
              const AuthGuard(child: SmartAssistant()),
          '/doctor/list': (context) => const AuthGuard(child: DoctorList()),
          '/doctor/profile': (context) =>
              const AuthGuard(child: DoctorProfile()),
          '/doctor/book': (context) =>
              const AuthGuard(child: BookAppointment()),
          '/doctor/chat_list': (context) =>
              const AuthGuard(child: ChatList()),
          '/doctor/chat': (context) => const AuthGuard(child: ChatScreen()),
          '/doctor/call': (context) => const AuthGuard(child: AudioCall()),
        },
        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          );
        },
      ),
    );
  }
}
