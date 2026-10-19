import 'package:flutter/material.dart';

import 'dart:math' as math;

import 'package:aoun/core/constants/app_constants.dart';
import 'package:aoun/core/theme/app_colors.dart';
import 'package:aoun/core/theme/app_sizes.dart';
import 'package:aoun/core/theme/app_typography.dart';
import 'package:aoun/screens/auth/login_screen.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      image: 'assets/images/on_boarding/image3.jpg',
      title: 'أثرك يمتد للجميع',
      description:
          'مد يد العون لمن يحتاج، لتستطيع رفدًا وسندًا يحيي حياة الآخرين.',
    ),
    _OnboardingPageData(
      image: 'assets/images/on_boarding/image2.jpg',
      title: 'عون يأتيك حين تحتاجه',
      description: 'ما تحتاجه لمساعدةٍ قصيرة، غيرك يحتاجه بشدة. استعر ما ينقصك بكل سهولة ودع «رفد» يكون سندك الآمن.',
    ),
    _OnboardingPageData(
      image: 'assets/images/on_boarding/image1.jpg',
      title: 'اصنع التغيير بخطوة',
      description: 'انضم الآن إلى مجتمع «رفد» وابدأ رحلتك في صناعة الأثر الإيجابي وتبادل المنفعة.',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == _pages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goToNextPage() async {
    if (_isLastPage) {
      _openLogin();
      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _skipOnboarding() {
    _openLogin();
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _selectPage(int page) async {
    await _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.secondary,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = math.min(
              AppSizes.onboardingCardWidth,
              constraints.maxWidth - AppSizes.onboardingCardHorizontalInset * 2,
            );
            final cardHeight = math.min(
              AppSizes.onboardingCardHeight,
              constraints.maxHeight -
                  AppSizes.onboardingCardTop -
                  AppSizes.pLarge,
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                const CustomPaint(painter: _OnboardingBackdropPainter()),
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSizes.onboardingCardTop,
                    ),
                    child: SizedBox(
                      width: cardWidth,
                      height: cardHeight,
                      child: _OnboardingCard(
                        child: Column(
                          children: [
                            _OnboardingHeader(
                              isLastPage: _isLastPage,
                              onSkip: _skipOnboarding,
                            ),
                            const SizedBox(height: AppSizes.pSmall),
                            Expanded(
                              child: PageView.builder(
                                controller: _pageController,
                                reverse: true,
                                itemCount: _pages.length,
                                onPageChanged: (page) {
                                  setState(() => _currentPage = page);
                                },
                                itemBuilder: (context, index) {
                                  return _OnboardingPage(data: _pages[index]);
                                },
                              ),
                            ),
                            const SizedBox(height: AppSizes.pSmall),
                            _OnboardingFooter(
                              isLastPage: _isLastPage,
                              pageCount: _pages.length,
                              currentPage: _currentPage,
                              onSelectPage: _selectPage,
                              onNext: _goToNextPage,
                              onStart: _openLogin,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('onboarding-card'),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.onboardingCardRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSizes.pMedium),
      child: child,
    );
  }
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({required this.isLastPage, required this.onSkip});

  final bool isLastPage;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        Text(
          AppConstants.appName,
          style: AppTypography.h1.copyWith(
            color: AppColors.primary,
            fontSize: AppTypography.sizeH1,
          ),
        ),
        const Spacer(),
        if (!isLastPage)
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              backgroundColor: AppColors.scaffoldBackground,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              minimumSize: const Size(48, 36),
              shape: const StadiumBorder(),
            ),
            child: Text(
              'تخطي',
              style: AppTypography.body.copyWith(
                fontSize: AppTypography.sizeSmall,
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

class _OnboardingFooter extends StatelessWidget {
  const _OnboardingFooter({
    required this.isLastPage,
    required this.pageCount,
    required this.currentPage,
    required this.onSelectPage,
    required this.onNext,
    required this.onStart,
  });

  final bool isLastPage;
  final int pageCount;
  final int currentPage;
  final ValueChanged<int> onSelectPage;
  final VoidCallback onNext;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final pageIndicator = _PageIndicator(
      count: pageCount,
      currentPage: currentPage,
      onSelect: onSelectPage,
    );

    if (isLastPage) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: AppSizes.buttonHeight,
            child: ElevatedButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
              label: const Text('ابدأ الآن'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textLight,
                textStyle: AppTypography.buttonLabel,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: const StadiumBorder(),
                elevation: 5,
                shadowColor: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.pSmall),
          pageIndicator,
        ],
      );
    }

    return SizedBox(
      height: AppSizes.buttonHeight,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Expanded(child: Center(child: pageIndicator)),
          IconButton.filled(
            tooltip: 'التالي',
            onPressed: onNext,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textLight,
              fixedSize: const Size(48, 48),
            ),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.image,
    required this.title,
    required this.description,
  });

  final String image;
  final String title;
  final String description;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final imageHeight = math.min(
          AppSizes.onboardingIllustrationHeight,
          constraints.maxHeight * 0.62,
        );

        return SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: imageHeight,
                width: double.infinity,
                margin: const EdgeInsets.only(
                  top: AppSizes.pSmall,
                  left: AppSizes.pSmall,
                  right: AppSizes.pSmall,
                ),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBackground,
                  borderRadius: BorderRadius.circular(AppSizes.rMedium),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSizes.rMedium),
                  border: Border.all(
                    color: AppColors.secondary.withValues(alpha: 0.8),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  data.image,
                  fit: BoxFit.cover,
                  semanticLabel: data.title,
                ),
              ),
              const SizedBox(height: AppSizes.pMedium),
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: AppTypography.h1.copyWith(fontSize: 20),
              ),
              const SizedBox(height: AppSizes.pSmall),
              Text(
                data.description,
                textAlign: TextAlign.center,
                style: AppTypography.bodySecondary.copyWith(
                  fontSize: 13,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: AppSizes.pSmall),
            ],
          ),
        );
      },
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({
    required this.count,
    required this.currentPage,
    required this.onSelect,
  });

  final int count;
  final int currentPage;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: List.generate(count, (index) {
        final selected = index == currentPage;
        return Semantics(
          button: true,
          selected: selected,
          label: 'الصفحة ${index + 1}',
          child: InkWell(
            onTap: () => onSelect(index),
            customBorder: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: selected ? 16 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.secondary,
                  borderRadius: BorderRadius.circular(AppSizes.rCircular),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _OnboardingBackdropPainter extends CustomPainter {
  const _OnboardingBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()..color = const Color(0xFFB7A496);
    canvas.drawRect(Offset.zero & size, base);

    final lowerBackground = Paint()..color = AppColors.primary;
    final lowerPath = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.62,
        size.width * 0.52,
        size.height * 0.73,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.83,
        size.width,
        size.height * 0.67,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(lowerPath, lowerBackground);

    final accent = Paint()..color = AppColors.textLight.withValues(alpha: 0.14);
    canvas.drawCircle(
      Offset(-size.width * 0.12, size.height * 0.2),
      size.width * 0.38,
      accent,
    );
    canvas.drawCircle(
      Offset(size.width * 1.08, size.height * 0.76),
      size.width * 0.24,
      accent,
    );
  }

  @override
  bool shouldRepaint(_OnboardingBackdropPainter oldDelegate) => false;
}
