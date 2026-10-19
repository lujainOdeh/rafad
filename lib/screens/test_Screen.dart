import 'package:flutter/material.dart';
import '../database_tester.dart'; // استدعاء ملف الاختبار

class TestScreen extends StatelessWidget {
  const TestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('شاشة الاختبار')),
      body: Center(
        child: ElevatedButton(
          // هذا هو الزر الذي سيشغل الاختبار
          onPressed: () async {
            // استدعاء دالة الاختبار عند الضغط
            await DatabaseTester.runAllTests();
          },
          child: const Text('تشغيل اختبارات قاعدة البيانات'),
        ),
      ),
    );
  }
}