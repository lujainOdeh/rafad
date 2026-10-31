import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';
import 'package:aoun/screens/core/theme/app_typography.dart';

class OnboardingNavigation extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onStart;

  const OnboardingNavigation({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onNext,
    required this.onSkip,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLastPage = currentPage == totalPages - 1;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.pXLarge,
        vertical: AppSizes.pLarge,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: isLastPage
                ? SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonHeight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.dark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.rLarge),
                        ),
                      ),
                      onPressed: onStart,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.arrow_back,
                            color: AppColors.textLight,
                            size: AppSizes.onboardingIconSize,
                          ),
                          SizedBox(width: AppSizes.pSmall),
                          Text("ابدأ الآن", style: AppTypography.buttonLabel),
                        ],
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    // In RTL, the first child appears on the right.
                    // Image shows 'أكمل' on the right, 'تخطي' on the left.
                    children: [
                      _buildNavButton("أكمل", onNext),
                      _buildNavButton("تخطي", onSkip, isTransparent: true),
                    ],
                  ),
          ),
          const SizedBox(height: AppSizes.pLarge),
          _buildPageIndicator(),
        ],
      ),
    );
  }

  Widget _buildNavButton(
    String text,
    VoidCallback onPressed, {
    bool isTransparent = false,
  }) {
    return TextButton(
      style: TextButton.styleFrom(
        backgroundColor: isTransparent ? Colors.transparent : AppColors.dark,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.pLarge,
          vertical: AppSizes.pMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.rLarge),
        ),
      ),
      onPressed: onPressed,
      child: Text(
        text,
        style: AppTypography.buttonLabel.copyWith(
          color: isTransparent ? AppColors.secondary : AppColors.textLight,
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        totalPages,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: AppSizes.pSmall / 2),
          height: 6,
          width: currentPage == index ? 24 : 6,
          decoration: BoxDecoration(
            color: currentPage == index
                ? const Color(0xFF35191D)
                : AppColors.secondary,
            borderRadius: BorderRadius.circular(AppSizes.rSmall / 2),
          ),
        ),
      ),
    );
  }
}
