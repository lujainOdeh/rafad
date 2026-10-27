import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:aoun/core/constants/app_constants.dart';
import 'package:aoun/core/theme/app_colors.dart';
import 'package:aoun/screens/splash_screen.dart';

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
      home: const SplashScreen(),
    );
  }
}
