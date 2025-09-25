import 'package:flutter/material.dart';
import 'package:pranikah/provider/answer-session.dart';
import 'package:pranikah/provider/auth_provider.dart';
import 'package:pranikah/provider/pasien-information.dart';
import 'package:pranikah/provider/question.dart';
import 'package:pranikah/provider/screening_form_provider.dart';
import 'package:pranikah/provider/user_provider.dart';
import 'package:pranikah/screens/auth/login/login_screen.dart';
import 'package:pranikah/screens/opening/opening_screen.dart';
import 'package:pranikah/screens/riwayat-screening/detail-riwayat/detail_iwayat_screen.dart';
import 'package:pranikah/screens/riwayat-screening/riwayat_screening.dart';
import 'package:pranikah/screens/screening-health/get_start_screening.dart';
import 'package:pranikah/screens/screening-health/question.dart';
import 'package:pranikah/screens/screening-health/step/step1.dart';
import 'package:pranikah/screens/users/home/home_screen.dart';
import 'package:pranikah/utils/app_theme.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ScreeningFormProvider()),
        ChangeNotifierProvider(create: (_) => PasienInformationProvider()),
        ChangeNotifierProvider(create: (_) => QuestionProvider()),
        ChangeNotifierProvider(create: (_) => AnswerSessionProvider()),
      ],
      child: MaterialApp(
        title: 'Pranikah',

        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const OpeningScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/home-screen': (context) => const HomeScreen(),
          '/screening-health': (context) => const Step1(),
          '/get-start': (context) => const GetStartScreening(),
          "/question": (context) => const QuestionScreen(),
          '/riwayat-skrining': (context) => const RiwayatScreening(),
          '/detail-riwayat': (context) => const DetailRiwayatScreen(),
        },
      ),
    );
  }
}
