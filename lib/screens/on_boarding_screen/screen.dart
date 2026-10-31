import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/on_boarding_screen/OnboardingCard/onboarding_navigation.dart';
import 'package:aoun/screens/on_boarding_screen/OnboardingCard/animated_onboarding_background.dart';
import 'package:aoun/screens/on_boarding_screen/OnboardingCard/onboarding_page_content.dart';
import 'package:aoun/screens/on_boarding_screen/OnboardingCard/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _skipToLastPage() {
    _pageController.animateToPage(
      onboardingData.length - 1,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  void _finishOnboarding() {
    // IMPORTANT: Verifying the login route
    // Since I cannot read your project's local router config (e.g., main.dart or app_router.dart),
    // please verify if your login route is named '/login'.
    // If you are using go_router or a different naming convention, update this string.
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Stack(
          children: [
            // 1. Background strictly listens to scrolling, independent of content
            AnimatedOnboardingBackground(pageController: _pageController),

            // 2. Content view
            PageView.builder(
              controller: _pageController,
              itemCount: onboardingData.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return OnboardingPageContent(data: onboardingData[index]);
              },
            ),

            // 3. Navigation Overlay
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: OnboardingNavigation(
                  currentPage: _currentPage,
                  totalPages: onboardingData.length,
                  onNext: _goToNextPage,
                  onSkip: _skipToLastPage,
                  onStart: _finishOnboarding,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
