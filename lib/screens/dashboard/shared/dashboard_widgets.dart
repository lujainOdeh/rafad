
import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_typography.dart';
import 'package:aoun/screens/dashboard/shared/dashboard_constants.dart';

// رسالة مؤقتة للأزرار التي لم تُبرمج بعد
void showDashboardPlaceholder(BuildContext context, String label) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        '$label قيد التنفيذ',
        textDirection: TextDirection.rtl,
        style: AppTypography.body.copyWith(
          color: AppColors.textLight,
          fontSize: 13,
        ),
      ),
      backgroundColor: AppColors.primary,
    ),
  );
}

// عنصر في قائمة الوصول السريع
class DashboardMenuItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const DashboardMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });
}

// الهيدر العنابي مع الدائرة البيج والخط المتموج
class DashboardHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onNotificationsPressed;

  const DashboardHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onNotificationsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(28),
        bottomRight: Radius.circular(28),
      ),
      child: Container(
        width: double.infinity,
        height: DashboardConstants.headerHeight,
        color: AppColors.primary,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _HeaderWavePainter()),
            ),
            Positioned(
              top: -36,
              right: -28,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              top: 36,
              left: 8,
              child: IconButton(
                tooltip: 'الإشعارات',
                onPressed: onNotificationsPressed,
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.secondary,
                ),
              ),
            ),
            Positioned(
              right: 20,
              left: 60,
              bottom: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.right,
                    style: AppTypography.h1.copyWith(
                      color: AppColors.textLight,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    style: AppTypography.body.copyWith(
                      color: AppColors.secondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textLight.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.6,
        size.width * 0.55,
        size.height * 0.82,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 1.02,
        size.width,
        size.height * 0.86,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// عنوان القسم مع رابط "عرض الكل" اختياري
class DashboardSectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const DashboardSectionTitle({
    super.key,
    required this.title,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTypography.h1.copyWith(fontSize: 15),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'عرض الكل',
                  style: AppTypography.body.copyWith(
                    color: AppColors.primary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_back,
                  size: 14,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// بطاقة المعلومات (اسم الجمعية أو اللجنة مع شارة معتمد)
class DashboardInfoCard extends StatelessWidget {
  final String organizationName;

  const DashboardInfoCard({super.key, required this.organizationName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: DashboardConstants.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            organizationName,
            textAlign: TextAlign.right,
            style: AppTypography.h1.copyWith(
              fontSize: 20,
              color: AppColors.textPrimary.withValues(alpha: 0.35),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_rounded,
                  size: 12,
                  color: AppColors.success,
                ),
                const SizedBox(width: 4),
                Text(
                  'معتمد',
                  style: AppTypography.bodySecondary.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// بطاقة إحصائية: أيقونة فوق، ثم قيمة (placeholder)، ثم الاسم
class DashboardStatCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;

  const DashboardStatCard({
    super.key,
    required this.label,
    required this.icon,
    this.value = '—',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: DashboardConstants.statCardHeight,
      padding: const EdgeInsets.all(12),
      decoration: DashboardConstants.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          Text(
            value,
            style: AppTypography.h1.copyWith(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.right,
            style: AppTypography.body.copyWith(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// بطاقة قائمة (الطلبات الجديدة / الإشعارات)
class DashboardListCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const DashboardListCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: DashboardConstants.cardDecoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(DashboardConstants.cardRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DashboardConstants.cardRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.right,
                        style: AppTypography.body.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        textAlign: TextAlign.right,
                        style: AppTypography.bodySecondary.copyWith(
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// بطاقة الوصول السريع: عنوان ثم صفوف مفصولة بخط
class DashboardQuickAccessCard extends StatelessWidget {
  final List<DashboardMenuItem> items;

  const DashboardQuickAccessCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: DashboardConstants.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الوصول السريع',
            style: AppTypography.h1.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, color: AppColors.secondary),
            _QuickAccessRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _QuickAccessRow extends StatelessWidget {
  final DashboardMenuItem item;

  const _QuickAccessRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(item.icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                item.label,
                textAlign: TextAlign.right,
                style: AppTypography.body.copyWith(fontSize: 12),
              ),
            ),
            const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// سطر الختام في أسفل الصفحة
class DashboardFooter extends StatelessWidget {
  const DashboardFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'معاً نصنع أثراً أجمل - رفد',
        style: AppTypography.bodySecondary.copyWith(
          fontSize: 10,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}