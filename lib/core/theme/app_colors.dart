import 'package:flutter/material.dart';

class AppColors {
  //._ -> منع إنشاء نسخة من الكلاس
  AppColors._();


  
  // Primary: للبار العلوي، الأزرار الأساسية، العناوين الهامة
  static const Color primary = Color(0xFF4A1C21); //عنابي غامق
  
  // Dark: للعناصر الداكنة الأخرى
  static const Color dark = Color(0xFF2D1619); // شبه أسود عأحمر
  
  // Secondary: للعناصر الثانوية والخلفيات الفاتحة
  static const Color secondary = Color(0xFFD4C4B5); // البيج 
  
  // --- ألوان الخلفيات والنصوص ---

  // خلفية التطبيق العامة (من صورة الـ Splash و Onboarding)
  static const Color scaffoldBackground = Color(0xFFE8E0D7); // البيج الفاتح 
  
  // خلفية الكروت أو العناصر البيضاء 
  static const Color cardBackground = Colors.white;

  // ألوان النصوص
  static const Color textPrimary = Color(0xFF2D1619); // النص الأساسي الغامق
  static const Color textSecondary = Color(0xFF757575); // نص توضيحي سكني
  static const Color textLight = Colors.white; // للنصوص فوق الألوان الغامقة
  //  ألوان إضافية للعناصر 
  static const Color success = Color(0xFF81C784); // أخضر فاتح 
  static const Color warning = Color(0xFFFFD54F); // أصفر 
  static const Color info = Color(0xFF64B5F6);    // أزرق 
}