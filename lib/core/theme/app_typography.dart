import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();


  static const String fontFamily = 'Cairo';

  //  أحجام الخطوط  
  static const double sizeH1 = 24.0; // للعناوين الكبيرة 
  static const double sizeBody = 16.0; // للنصوص الأساسية
  static const double sizeButton = 16.0; // لنصوص الأزرار
  static const double sizeSmall = 12.0; // للنصوص الثانوية والـ Badges

  //  ستايلات النصوص الجاهزة 

  // ستايل العنوان الكبير (داكن، عريض)
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeH1,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    height: 1.4, //مسافة بين السطور 
  );

  // ستايل النص الأساسي 
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeBody,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  // ستايل النص التوضيحي الرمادي 
  static TextStyle bodySecondary = body.copyWith(
    color: AppColors.textSecondary,
    fontSize: 14.0,
  );

  // ستايل نص الزر (فاتح، عريض)
  static const TextStyle buttonLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: sizeButton,
    fontWeight: FontWeight.w600,
    color: AppColors.textLight,
  );
}