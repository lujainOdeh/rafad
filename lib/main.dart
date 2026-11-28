import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:aoun/screens/core/constants/app_constants.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/splash_screen.dart';
import 'package:aoun/screens/users_auth/auth/login_screen.dart';
import 'package:aoun/screens/users_auth/auth/register_screen.dart';
import 'package:aoun/screens/home/home_screen.dart';
import 'package:aoun/screens/dashboard/charity_dashboard.dart';
import 'package:aoun/screens/dashboard/zakat_dashboard.dart';
import 'package:aoun/screens/users_auth/Users_Chose_Type_Screen.dart';

import 'firebase/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const RafadApp());
}

class RafadApp extends StatelessWidget {
  const RafadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Cairo',
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      ),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/choose-type': (_) => const UsersChoseTypeScreen(),
        '/signup': (_) => const RegisterScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const HomeScreen(),
        '/charity-dashboard': (_) => const CharityDashboard(),
        '/zakat-dashboard': (_) => const ZakatDashboard(),
      },
        home: const SplashScreen(),
       //home: const CharityDashboard(),   // لاختبار الجمعية
       // home: const ZakatDashboard(),  // لاختبار لجنة الزكاة
    );
  }
}