import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:aoun/screens/core/constants/app_constants.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';
import 'package:aoun/screens/core/theme/app_typography.dart';
import 'package:aoun/screens/on_boarding_screen/screen.dart';

// شاشة البداية هي الواجهة الأولى التي يظهرها التطبيق عند التشغيل.
// وتقوم بتمثيل هوية التطبيق بصرياً عبر خلفية متدرجة، شعار يبرز العلامة التجارية，
// ومؤشر تحميل يعكس أن التطبيق ما زال في مرحلة الإعداد والتهيئة.

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// هذه الفئة تتحكم في دورة حياة الحركة داخل شاشة البداية.
// وتُستخدم وحدة التحكم في الرسوم المتحركة لتشغيل المؤثرات البصرية أثناء التمهيد.
class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // كائن الرسوم المتحركة الذي يكرر الحركة في الخلفية ومؤشر التحميل.
  late final AnimationController _loadingController;
  late final AnimationController _decorationController;
  Timer? _onboardingTimer;

  @override
  void initState() {
    super.initState();
    // يحرّك شريط التحميل بدورة مدتها 2.8 ثانية.
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
    // تستغرق دورة الزخارف 8 ثوانٍ لتتحرك النقاط ببطء على محيط الحلقات.
    _decorationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _onboardingTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      );
    });
  }

  @override
  void dispose() {
    // نحطم الرسوم المتحركة عند اختفاء الشاشة لتجنب تسريب الذاكرة.
    _onboardingTimer?.cancel();
    _loadingController.dispose();
    _decorationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // يتم تعبئة الشاشة بالكامل لتوفير تجربة افتتاحية كاملة ومتماسكة.
      body: LayoutBuilder(
        builder: (context, constraints) {
          // نستخدم ارتفاع الشاشة لتحديد مواضع العناصر بشكل متجاوب مع مختلف الأحجام.
          final height = constraints.maxHeight;

          return Stack(
            fit: StackFit.expand,
            children: [
              // يضيف التدرج اللوني الجو البصري الخاص بالهوية والرسالة التجارية.
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.66, 1],
                    colors: [
                      AppColors.secondary,
                      
                      AppColors.primary,
                      AppColors.dark,
                    ],
                  ),
                ),
              ),
              // هذا الرسم المتحرك يضيف دوائر متحركة وأشكال زخرفية في الخلفية.
              AnimatedBuilder(
                animation: _decorationController,
                builder: (context, child) => CustomPaint(
                  painter: _SplashDecorationPainter(
                    _decorationController.value,
                  ),
                ),
              ),
              // يتم وضع قسم الهوية التجارية في أعلى الشاشة ليبرز اسم التطبيق وشعاره.
              Positioned(
                top: height * 0.14,
                left: 20,
                right: 20,
                child: const _Branding(),
              ),
              // يوضَع مؤشر التحميل أسفل الصفحة ليؤكد أن التطبيق ما زال يعمل في مرحلة التهيئة.
              Positioned(
                top: height * 0.635,
                left: 0,
                right: 0,
                child: _LoadingIndicator(animation: _loadingController),
              ),
            ],
          );
        },
      ),
    );
  }
}

// هذا الجزء يُظهر هوية التطبيق في شاشة البداية: الشعار، الاسم، والرسالة اللفظية.
class _Branding extends StatelessWidget {
  const _Branding();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // حاوية مستديرة تحيط بالشعار وتمنحه بعداً بصرياً ووضوحاً بصرياً مع حدود خفيفة.
        const SizedBox(height: 7),
        Image.asset(
          'assets/images/logo/Burgundy_and_Beige_Flow_Emblem.png',
          fit: BoxFit.contain,
          width: 80,
          height: 80,
        ),
        const SizedBox(height: 7),
        // اسم التطبيق الأساسي مستخرج من الثوابت المركزية لتوحيد النص عبر المشروع.
        Text(
          AppConstants.appName,
          style: AppTypography.h1.copyWith(
            color: AppColors.primary,
            fontSize: 25,
            height: 1.25,
          ),
        ),
        // الاسم التجاري الثانوي يضيف طبقة إضافية من هوية العلامة.
        const Text(
          'Rafad',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: AppSizes.pLarge,
            height: 1.3,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        // الشعار النصي يعبر عن الرسالة والقيمة الأساسية للتطبيق باللغة العربية.
        Text(
          'العطاء الذي يصل، والأثر الذي يبقى',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            color: AppColors.textPrimary.withValues(alpha: 0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

// هذا القسم يعبّر عن حالة التطبيق أثناء التهيئة من خلال شريط تقدم ومؤشرات بسيطة.
class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // شريط التقدم يكون ضيقاً ومستديراً ليطابق أسلوب الواجهة الهادئ والأنيق.
        SizedBox(
          width: 122,
          height: 7,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                // يقوم Painter الخاص برسم الجزء المتحرك داخل الشريط بناءً على قيمة الحركة الحالية.
                return CustomPaint(
                  painter: _LoadingBarPainter(animation.value),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        // النص ومؤشرات التحميل تم توجيهها من اليمين لليسار لتتوافق مع الاتجاه العربي.
        Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.rtl,
          children: [
            Text(
              'جاري التحميل',
              style: AppTypography.body.copyWith(
                color: AppColors.secondary.withValues(alpha: 0.92),
                fontSize: AppTypography.sizeSmall,
              ),
            ),
            const SizedBox(width: 3),
            // النقط الصغيرة تعطي إحساساً بالحركة دون تشتيت الانتباه عن نص التحميل.
            ...List.generate(3, (index) {
              return Container(
                width: 3,
                height: 3,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
              );
            }),
          ],
        ),
      ],
    );
  }
}

// هذا الـ Painter يرسم شريط تقدم التحميل ويعكس التقدم الحالي في عملية التهيئة.
class _LoadingBarPainter extends CustomPainter {
  const _LoadingBarPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // الخلفية الداكنة تمثل المسار الكامل للشريط، بينما الجزء المضيء يوضح التقدم الفعلي.
    final track = Paint()..color = AppColors.dark.withValues(alpha: 0.72);
    final segment = Paint()..color = AppColors.secondary;
    final radius = Radius.circular(size.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, radius),
      track,
    );

    // تم تخصيص نحو 62% من العرض للجزء المتحرك، مما يعطي انسياباً أكثر طبيعية في الحركة.
    final segmentWidth = size.width * 0.62;
    final left = (size.width + segmentWidth) * progress - segmentWidth;
    final rect = Rect.fromLTWH(
      left,
      0,
      segmentWidth,
      size.height,
    ).intersect(Offset.zero & size);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), segment);
  }

  @override
  bool shouldRepaint(_LoadingBarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// هذا الـ Painter يضيف الحركة الزخرفية في الخلفية لتكمل تجربة شاشة البداية.
// فهو يرسم دوائر، أحزمة دائرية، ونقاط تتحرك ضمن مسارات محددة حسب قيمة التقدم.
class _SplashDecorationPainter extends CustomPainter {
  _SplashDecorationPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // نستخدم قيمة موحدة لتبقى الحسابات النسبية ثابتة مهما تغير حجم الشاشة.
    final unit = math.min(size.width, size.height);
    final orbitPaint = Paint()
      ..color = const Color.fromARGB(255, 207, 186, 167).withValues(alpha: 0.26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final fixedDot = Paint()..color = AppColors.secondary;
    final movingDot = Paint()..color = AppColors.primary;

    // الحلقات الدائرية تعطي إحساساً بالاستدارة والمرونة في الخلفية.
    canvas.drawCircle(
      Offset(size.width * 0.51, size.height * 0.205),
      unit * 0.25,
      orbitPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.64, size.height * 0.84),
      unit * 0.33,
      orbitPaint,
    );

    // الدوائر الناعمة تضيف عمقاً بصرياً وتساعد على إبراز الهوية البصرية للواجهة.
    canvas.drawCircle(
      Offset(size.width * 0.89, size.height * 0.59),
      unit * 0.44,
      Paint()..color = AppColors.secondary.withValues(alpha: 0.27),
    );
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.045),
      unit * 0.115,
      Paint()..color = AppColors.textPrimary.withValues(alpha: 0.36),
    );
    canvas.drawCircle(
      Offset(size.width * 0.015, size.height * 0.545),
      unit * 0.03,
      Paint()..color = AppColors.textPrimary.withValues(alpha: 0.62),
    );
    canvas.drawCircle(
      Offset(size.width * 0.05, size.height * 0.98),
      unit * 0.07,
      Paint()..color = AppColors.secondary.withValues(alpha: 0.32),
    );

    // جميع النقاط الزخرفية تتحرك في مدارات بطيئة ومتناسقة لتأكيد التدرج الحركي.
    final phase = progress * 2 * math.pi;
    final topCenter = Offset(size.width * 0.51, size.height * 0.205);
    final bottomCenter = Offset(size.width * 0.64, size.height * 0.84);

    // نستخدم أنصاف أقطار الحلقات نفسها لضمان بقاء كل نقطة على محيط دائرتها.
    final orbitRadiusTop = unit * 0.25;
    final orbitRadiusBottom = unit * 0.33;

    canvas.drawCircle(
      topCenter +
          Offset(
            orbitRadiusTop * math.cos(phase),
            orbitRadiusTop * math.sin(phase),
          ),
      5.0,
      movingDot,
    );
    canvas.drawCircle(
      topCenter +
          Offset(
            orbitRadiusTop * math.cos(phase + 1.4),
            orbitRadiusTop * math.sin(phase + 1.4),
          ),
      5.0,
      movingDot,
    );
    canvas.drawCircle(
      topCenter +
          Offset(
            orbitRadiusTop * math.cos(phase + 2.7),
            orbitRadiusTop * math.sin(phase + 2.7),
          ),
      5.0,
      movingDot,
    );
    canvas.drawCircle(
      bottomCenter +
          Offset(
            orbitRadiusBottom * math.cos(phase + 0.7),
            orbitRadiusBottom * math.sin(phase + 0.7),
          ),
      5.0,
      fixedDot,
    );
    canvas.drawCircle(
      bottomCenter +
          Offset(
            orbitRadiusBottom * math.cos(phase + 2.1),
            orbitRadiusBottom * math.sin(phase + 2.1),
          ),
      5.0,
      fixedDot,
    );
    canvas.drawCircle(
      bottomCenter +
          Offset(
            orbitRadiusBottom * math.cos(phase + 3.6),
            orbitRadiusBottom * math.sin(phase + 3.6),
          ),
      5.0,
      fixedDot,
    );
  }

  @override
  bool shouldRepaint(_SplashDecorationPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
