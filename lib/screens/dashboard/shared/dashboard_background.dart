import 'package:flutter/material.dart';

import 'package:aoun/screens/core/theme/app_colors.dart';

class DashboardBackground extends StatelessWidget {
  final Widget child;

  // true: الشكل السفلي على اليسار (الجمعية)
  // false: الشكل السفلي على اليمين (لجنة الزكاة)
  final bool bottomShapeOnLeft;

  const DashboardBackground({
    super.key,
    required this.child,
    this.bottomShapeOnLeft = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _DashboardBackgroundPainter(
              bottomShapeOnLeft: bottomShapeOnLeft,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DashboardBackgroundPainter extends CustomPainter {
  final bool bottomShapeOnLeft;

  const _DashboardBackgroundPainter({required this.bottomShapeOnLeft});

  @override
  void paint(Canvas canvas, Size size) {
    // الخلفية البيج الفاتح
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.scaffoldBackground,
    );

    // دالة تعكس الإحداثيات الأفقية عند تبديل جهة الشكل السفلي
    double mx(double fraction) => bottomShapeOnLeft
        ? size.width * fraction
        : size.width * (1 - fraction);

    // الخطوط المتموجة الرقيقة
    final linePaint = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final firstWave = Path()
      ..moveTo(0, size.height * 0.30)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.27,
        size.width * 0.5,
        size.height * 0.32,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.37,
        size.width,
        size.height * 0.31,
      );
    canvas.drawPath(firstWave, linePaint);

    final secondWave = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.58,
        size.width * 0.6,
        size.height * 0.64,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.69,
        size.width,
        size.height * 0.63,
      );
    canvas.drawPath(secondWave, linePaint);

    // الشكل السفلي بالعنابي والبيج
    final burgundy = Paint()..color = AppColors.primary;
    final beige = Paint()..color = AppColors.secondary;

    final bottomOuter = Path()
      ..moveTo(mx(0), size.height)
      ..lineTo(mx(0), size.height * 0.84)
      ..quadraticBezierTo(
        mx(0.14),
        size.height * 0.92,
        mx(0.3),
        size.height,
      )
      ..close();
    canvas.drawPath(bottomOuter, burgundy);

    final bottomInner = Path()
      ..moveTo(mx(0), size.height)
      ..lineTo(mx(0), size.height * 0.92)
      ..quadraticBezierTo(
        mx(0.08),
        size.height * 0.95,
        mx(0.16),
        size.height,
      )
      ..close();
    canvas.drawPath(bottomInner, beige);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}