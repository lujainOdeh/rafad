import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../database_tester.dart'; // استدعاء ملف الاختبار

class TestScreen extends StatelessWidget {
  const TestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('شاشة الاختبار')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            try {
              // 1. Generate an anonymous authentication token
              await FirebaseAuth.instance.signInAnonymously();
              if (kDebugMode) {
                print('✅ Logged in anonymously!');
              }

              // 2. Run the tests with the active token
              await DatabaseTester.runAllTests();
            } catch (e) {
              print('❌ Auth Error: $e');
            }
          },
          child: const Text('Run Database Tests'),

        ),
      ),
    );
  }
}