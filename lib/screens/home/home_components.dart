import 'package:flutter/material.dart';

import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';
import 'package:aoun/screens/core/theme/app_typography.dart';

class HomeBackground extends StatelessWidget {
  final Widget child;

  const HomeBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _HomeBackgroundPainter())),
        child,
      ],
    );
  }
}

class HomeHeader extends StatelessWidget {
  final VoidCallback onMenuPressed;
  final VoidCallback onNotificationsPressed;

  const HomeHeader({
    super.key,
    required this.onMenuPressed,
    required this.onNotificationsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'القائمة',
          onPressed: onMenuPressed,
          icon: const Icon(Icons.menu_rounded),
        ),
        IconButton(
          tooltip: 'الإشعارات',
          onPressed: onNotificationsPressed,
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('رَفَد', style: AppTypography.h1.copyWith(fontSize: 22)),
            const Text(
              'rafad',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(width: AppSizes.pSmall),
        Image.asset(
          'assets/images/logo/Minimal_Rafad_Burgundy_Logo_Mark.png',
          width: 48,
          height: 48,
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}

class HomeSearchField extends StatelessWidget {
  final TextEditingController controller;

  const HomeSearchField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textDirection: TextDirection.rtl,
      textInputAction: TextInputAction.search,
      style: AppTypography.body.copyWith(fontSize: 12),
      decoration: InputDecoration(
        hintText: 'ابحث عن جهاز أو طلب',
        hintStyle: AppTypography.bodySecondary.copyWith(fontSize: 10),
        prefixIcon: const Icon(Icons.search_rounded, size: 18),
        filled: true,
        fillColor: AppColors.cardBackground.withValues(alpha: 0.72),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.pMedium,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.rMedium),
          borderSide: const BorderSide(color: AppColors.primary, width: 0.6),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.rMedium),
          borderSide: const BorderSide(color: AppColors.primary, width: 0.6),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.rMedium),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground.withValues(alpha: 0.78),
      borderRadius: BorderRadius.circular(AppSizes.rMedium),
      elevation: 2,
      shadowColor: AppColors.dark.withValues(alpha: 0.25),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.rMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.pSmall),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 23),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body.copyWith(fontSize: 10, height: 1.25),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const HomeBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  static const _items = [
    (label: 'الملف الشخصي', icon: Icons.person_outline_rounded),
    (label: 'التبرع', icon: Icons.volunteer_activism_outlined),
    (label: 'الاستعارة', icon: Icons.handshake_outlined),
    (label: 'الإعدادات', icon: Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(AppSizes.rLarge),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.pSmall,
          vertical: 4,
        ),
        child: Row(
          children: [
            for (var index = 0; index < _items.length; index++)
              Expanded(
                child: _BottomNavItem(
                  label: _items[index].label,
                  icon: _items[index].icon,
                  selected: index == selectedIndex,
                  onTap: () => onDestinationSelected(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.textLight : AppColors.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.rLarge),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.rLarge),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body.copyWith(
                color: color,
                fontSize: 8,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(AppColors.scaffoldBackground, BlendMode.srcOver);

    final topBurgundy = Paint()..color = AppColors.primary;
    final topBeige = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.7);
    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.58, 0)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.06,
        0,
        size.height * 0.19,
      )
      ..close();
    canvas.drawPath(topPath, topBurgundy);

    final topInnerPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.42, 0)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.08,
        0,
        size.height * 0.25,
      )
      ..close();
    canvas.drawPath(topInnerPath, topBeige);

    final bottomBurgundy = Paint()..color = AppColors.primary;
    final bottomBeige = Paint()..color = AppColors.secondary;
    final bottomPath = Path()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width * 0.65, size.height)
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.91,
        size.width,
        size.height * 0.78,
      )
      ..close();
    canvas.drawPath(bottomPath, bottomBurgundy);

    final bottomInnerPath = Path()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width * 0.78, size.height)
      ..quadraticBezierTo(
        size.width * 0.91,
        size.height * 0.91,
        size.width,
        size.height * 0.84,
      )
      ..close();
    canvas.drawPath(bottomInnerPath, bottomBeige);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
