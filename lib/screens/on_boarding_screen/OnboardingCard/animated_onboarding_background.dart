import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';


class AnimatedOnboardingBackground extends StatelessWidget {
  final PageController pageController;

  const AnimatedOnboardingBackground({
    super.key,
    required this.pageController,
  }) ;

  @override
  Widget build(BuildContext context) {
    // AnimatedBuilder listens to the controller continuously during the drag gesture
    return AnimatedBuilder(
      animation: pageController,
      builder: (context, child) {
        double page = 0.0;
        // Prevent crashes before the controller is attached to the PageView
        if (pageController.hasClients && pageController.position.hasContentDimensions) {
          page = pageController.page ?? 0.0;
        }
        return CustomPaint(
          size: Size.infinite,
          painter: _BackgroundCurvePainter(page: page),
        );
      },
    );
  }
}

class _BackgroundCurvePainter extends CustomPainter {
  final double page;

  _BackgroundCurvePainter({required this.page});

  @override
  void paint(Canvas canvas, Size size) {
     final double width = size.width;
    final double height = size.height;
    final Rect rect = Rect.fromLTWH(0, 0, width, height);

    // 2. Create the paint object using a shader instead of a solid color
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.center,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.dark,          // Your primary burgundy color
          AppColors.primary, // Dark brown for the bottom gradient fade
        ],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    final path = Path();
   

    // Refined coordinates matching the reference images
    // Y-values are percentages of screen height (0.0 is top, 1.0 is bottom)
    
    // Page 1: Slopes upwards from left to right
    const double p0Left = 0.65, p0Center = 0.55, p0Right = 0.45;
    
    // Page 2: Gentle dome
    const double p1Left = 0.55, p1Center = 0.45, p1Right = 0.55;
    
    // Page 3: High, pronounced dome
    const double p2Left = 0.55, p2Center = 0.25, p2Right = 0.55;

    double leftY = 0.0, centerY = 0.0, rightY = 0.0;

    if (page <= 0.0) {
      leftY = p0Left; centerY = p0Center; rightY = p0Right;
    } else if (page <= 1.0) {
      // Interpolate between Page 1 and Page 2 continuously during swipe
      leftY = ui.lerpDouble(p0Left, p1Left, page)!;
      centerY = ui.lerpDouble(p0Center, p1Center, page)!;
      rightY = ui.lerpDouble(p0Right, p1Right, page)!;
    } else if (page <= 2.0) {
      // Interpolate between Page 2 and Page 3 continuously during swipe
      double t = page - 1.0;
      leftY = ui.lerpDouble(p1Left, p2Left, t)!;
      centerY = ui.lerpDouble(p1Center, p2Center, t)!;
      rightY = ui.lerpDouble(p1Right, p2Right, t)!;
    } else {
      leftY = p2Left; centerY = p2Center; rightY = p2Right;
    }

    path.moveTo(0, height * leftY);
    // Quadratic bezier creates the smooth organic curve
    path.quadraticBezierTo(width * 0.5, height * centerY, width, height * rightY);
    path.lineTo(width, height);
    path.lineTo(0, height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BackgroundCurvePainter oldDelegate) {
    return oldDelegate.page != page; // Repaints every frame the scroll offset changes
  }
}