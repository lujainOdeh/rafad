import 'package:flutter/material.dart';
import 'package:aoun/screens/core/constants/app_constants.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';
import 'package:aoun/screens/core/theme/app_typography.dart';
import 'package:aoun/screens/on_boarding_screen/OnboardingCard/onboarding_item.dart';

class OnboardingPageContent extends StatelessWidget {
  final OnboardingItem data;

  const OnboardingPageContent({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pLarge),
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).padding.top + AppSizes.pMedium,
          ),
          const Text(AppConstants.appName, style: AppTypography.h1),
          const Spacer(flex: 1),
          // Responsive Illustration Container
          Flexible(
            flex: 6,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(
                  AppSizes.onboardingCardRadius,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                data.image,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Text(
                    "Illustration Missing\nCheck Assets",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),
          const Spacer(flex: 1),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: AppTypography.h1.copyWith(color: AppColors.textLight),
          ),
          const SizedBox(height: AppSizes.pMedium),
          Text(
            data.description,
            textAlign: TextAlign.center,
            style: AppTypography.bodySecondary.copyWith(
              color: AppColors.secondary,
              height: 1.6,
            ),
          ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }
}
