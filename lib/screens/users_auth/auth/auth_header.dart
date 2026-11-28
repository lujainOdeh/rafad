import 'package:flutter/material.dart';
import 'package:aoun/screens/core/constants/app_constants.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_typography.dart';

class AuthHeader extends StatelessWidget {
  final bool showLogo;
  final String? title;
  final String? subtitle;

  const AuthHeader({
    super.key,
    this.showLogo = false,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (showLogo) ...[
          const SizedBox(height: 40),
          Image.asset(
            'assets/images/logo/Burgundy_and_Beige_Flow_Emblem.png',
            width: 120,
            height: 120,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 12),
        ],
        Text(
          AppConstants.appName,
          style: AppTypography.h1.copyWith(
            color: AppColors.secondary,
            fontSize: 30,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Text(
          'Rafad',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 20,
            color: AppColors.secondary,
          ),
        ),
        if (title != null) ...[
          const SizedBox(height: 120),
          Text(
            title!,
            textAlign: TextAlign.center,
            style: AppTypography.h1.copyWith(
              color: AppColors.secondary,
              fontSize: 20,
            ),
          ),
        ],
        if (subtitle != null) ...[
          const SizedBox(height: 60),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: AppTypography.bodySecondary.copyWith(
              color: AppColors.secondary,
              fontSize: 14,
            ),
          ),
        ],
      ],
    );
  }
}
