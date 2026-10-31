import 'package:flutter/material.dart';

class Helpers {
  Helpers._();

  // إظهار رسالة تنبيه سريعة SnackBar للمستخدم
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
        ),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // إخفاء لوحة المفاتيح Keyboard يدوياً
  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }
}