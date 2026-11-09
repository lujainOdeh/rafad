import 'package:flutter/material.dart';

import 'package:aoun/screens/core/theme/app_colors.dart';

class DashboardConstants {
  DashboardConstants._();

  static const double pageHorizontalPadding = 16;
  static const double headerHeight = 150;
  static const double cardRadius = 16;
  static const double statCardHeight = 100;

  // الشكل الموحد لكل الكروت البيضاء في الداشبورد
  static final BoxDecoration cardDecoration = BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(cardRadius),
    border: Border.all(
      color: AppColors.secondary.withValues(alpha: 0.5),
      width: 0.6,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.dark.withValues(alpha: 0.12),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
}