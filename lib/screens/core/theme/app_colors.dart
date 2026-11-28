import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary: للبار العلوي، الأزرار الأساسية، العناوين الهامة
  static const Color primary = Color(0xFF4A1C21); // عنابي غامق

  // Dark: للعناصر الداكنة الأخرى
  static const Color dark = Color(0xFF2D1619); // شبه أسود محمر

  // Secondary: للعناصر الثانوية والخلفيات الفاتحة
  static const Color secondary = Color(0xFFD4C4B5); // البيج

  // --- ألوان الخلفيات والنصوص ---
  static const Color scaffoldBackground = Color(0xFFE8E0D7); // البيج الفاتح
  static const Color cardBackground = Colors.white;

  // ألوان النصوص
  static const Color textPrimary = Color(0xFF2D1619);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textLight = Colors.white;

  // --- إضافات مطابقة للديزاين في الصور ---
  static const Color accentGold = Color(
    0xFFC5A872,
  ); // الخط الذهبي الرفيع في الموجات
  static const Color mutedMauve = Color(
    0xFF8C7275,
  ); // الدائرة السفلية اليمنى / العلوية اليسرى
  static const Color softBlobBeige = Color(
    0xFFE2D7CC,
  ); // الدائرة الفاتحة في الزوايا
  static const Color borderColor = Color(
    0xFF9E8486,
  ); // حدود حقول الإدخال والكروت
  static const Color linkBlue = Color(0xFF4A789C); // رابط "إنشاء حساب"

  // ألوان إضافية للعناصر
  static const Color success = Color(0xFF81C784);
  static const Color warning = Color(0xFFFFD54F);
  static const Color info = Color(0xFF64B5F6);

  // Account-type selection screen.
  static const Color typeSelectionBackground = Color(0xFFF8F5F1);
  static const Color typeSelectionCardBorder = Color(0xFFE5D9CD);
  static const Color typeSelectionLogoBackground = Color(0xFFD4C4B5);

  // Authentication screens.
  static const Color authBackground = Color(0xFFF8F5F1);
  static const Color authFieldBackground = Color(0xFFFFFEFC);
}
