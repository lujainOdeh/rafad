import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';

class AuthWavesBackground extends StatelessWidget {
  final Widget child;
  final double? topHeight;

  const AuthWavesBackground({super.key, required this.child, this.topHeight});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gradientHeight =
            topHeight ?? constraints.maxHeight * AppSizes.authWaveHeightFactor;

        return Scaffold(
          backgroundColor: AppColors.authBackground,
          body: Stack(
            children: [
              Container(
                height: gradientHeight,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.dark,
                      AppColors.primary,
                      AppColors.secondary,
                      AppColors.authBackground,
                    ],
                    stops: [0.0, 0.35, 0.72, 1.0],
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _RafadWavesPainter()),
                ),
              ),
              SafeArea(child: child),
            ],
          ),
        );
      },
    );
  }
}

class _RafadWavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final goldLinePaint = Paint()
      ..color = AppColors.accentGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Fine curves across the top of the reference design.
    final topWave1 = Path()
      ..moveTo(0, size.height * 0.025)
      ..quadraticBezierTo(
        size.width * 0.45,
        -size.height * 0.015,
        size.width,
        size.height * 0.035,
      );
    canvas.drawPath(topWave1, goldLinePaint);

    final topWave2 = Path()
      ..moveTo(0, size.height * 0.15)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.02,
        size.width,
        size.height * 0.07,
      );
    canvas.drawPath(topWave2, goldLinePaint);

    final middleWavePaint = Paint()
      ..color = AppColors.borderColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final middleWave = Path()
      ..moveTo(0, size.height * 0.33)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.39,
        size.width,
        size.height * 0.34,
      );
    canvas.drawPath(middleWave, middleWavePaint);

    // الموجات السفلية (3 طبقات)
    final baseY = size.height * 0.84;

    // الطبقة 1: بيج غامق
    final wave1 = Path()
      ..moveTo(0, baseY + 10)
      ..quadraticBezierTo(
        size.width * 0.28,
        baseY - 25,
        size.width * 0.58,
        baseY + 5,
      )
      ..quadraticBezierTo(size.width * 0.82, baseY + 28, size.width, baseY - 8)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(wave1, Paint()..color = AppColors.secondary);
    canvas.drawPath(wave1, goldLinePaint);

    // الطبقة 2: عنابي متوسط
    final wave2 = Path()
      ..moveTo(0, baseY + 34)
      ..quadraticBezierTo(
        size.width * 0.35,
        baseY + 10,
        size.width * 0.68,
        baseY + 35,
      )
      ..quadraticBezierTo(size.width * 0.88, baseY + 48, size.width, baseY + 20)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(wave2, Paint()..color = AppColors.mutedMauve);
    canvas.drawPath(wave2, goldLinePaint);

    // الطبقة 3: عنابي غامق
    final wave3 = Path()
      ..moveTo(0, baseY + 58)
      ..quadraticBezierTo(
        size.width * 0.4,
        baseY + 42,
        size.width * 0.75,
        baseY + 62,
      )
      ..quadraticBezierTo(size.width * 0.9, baseY + 70, size.width, baseY + 48)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(wave3, Paint()..color = AppColors.dark);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
