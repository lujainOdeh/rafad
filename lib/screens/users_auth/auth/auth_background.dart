import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _AuthBackgroundPainter()),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class _AuthBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // التدرج اللوني الأساسي للخلفية (من العنابي الغامق إلى البيج)
    final backgroundRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final backgroundPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.dark,
          const Color(0xFF8C5C5B),
          AppColors.scaffoldBackground,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.4, 0.8],
      ).createShader(backgroundRect);

    canvas.drawRect(backgroundRect, backgroundPaint);

    final linePaint = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final topLine = Path()
      ..moveTo(0, size.height * 0.025)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.005,
        size.width * 0.55,
        size.height * 0.035,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.055,
        size.width,
        size.height * 0.01,
      );
    canvas.drawPath(topLine, linePaint);

    final middleLine = Path()
      ..moveTo(0, size.height * 0.24)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.27,
        size.width * 0.48,
        size.height * 0.22,
      )
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height * 0.18,
        size.width,
        size.height * 0.23,
      );
    canvas.drawPath(middleLine, linePaint);

    // التموجات السفلية الثلاثة
    final wave1Paint = Paint()..color = const Color(0xFFD3BBAE);
    final wave1Path = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.79,
        size.width * 0.5,
        size.height * 0.83,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.87,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(wave1Path, wave1Paint);

    final wave2Paint = Paint()..color = const Color(0xFF9F837A);
    final wave2Path = Path()
      ..moveTo(0, size.height * 0.86)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.83,
        size.width * 0.5,
        size.height * 0.88,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.93,
        size.width,
        size.height * 0.88,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(wave2Path, wave2Paint);

    final wave3Paint = Paint()..color = AppColors.primary;
    final wave3Path = Path()
      ..moveTo(0, size.height * 0.92)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.89,
        size.width * 0.5,
        size.height * 0.94,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.99,
        size.width,
        size.height * 0.93,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(wave3Path, wave3Paint);

    final waveLinePaint = Paint()
      ..color = AppColors.warning.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final waveLine = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.79,
        size.width * 0.5,
        size.height * 0.83,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.87,
        size.width,
        size.height * 0.82,
      );
    canvas.drawPath(waveLine, waveLinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
