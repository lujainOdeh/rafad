import 'package:flutter/material.dart';

import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';
import 'package:aoun/screens/core/theme/app_typography.dart';

class HomeDrawer extends StatelessWidget {
  final String userName;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onSignOut;

  const HomeDrawer({
    super.key,
    required this.userName,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onSignOut,
  });

  static const _items = [
    (label: 'الرئيسية', icon: Icons.home_outlined),
    (label: 'الملف الشخصي', icon: Icons.person_outline_rounded),
    (label: 'الجمعيات الخيرية', icon: Icons.account_balance_outlined),
    (label: 'لجان الزكاة', icon: Icons.volunteer_activism_outlined),
    (label: 'الحملات', icon: Icons.favorite_border_rounded),
    (label: 'التبرع', icon: Icons.card_giftcard_outlined),
    (label: 'الاستعارة', icon: Icons.handshake_outlined),
    (label: 'بحاجة لمساعدة؟', icon: Icons.support_agent_outlined),
    (label: 'الإعدادات', icon: Icons.settings_outlined),
    (label: 'الملاحظات', icon: Icons.chat_bubble_outline_rounded),
    (label: 'حول التطبيق', icon: Icons.info_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.cardBackground.withValues(alpha: 0.97),
      width: MediaQuery.sizeOf(context).width.clamp(280.0, 340.0),
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeader(userName: userName),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.pSmall),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return _DrawerItem(
                    label: item.label,
                    icon: item.icon,
                    selected: index == selectedIndex,
                    onTap: () => onDestinationSelected(index),
                  );
                },
              ),
            ),
            const Divider(height: 1, indent: 24, endIndent: 24),
            _DrawerItem(
              label: 'تسجيل الخروج',
              icon: Icons.logout_rounded,
              destructive: true,
              onTap: onSignOut,
            ),
            const SizedBox(height: AppSizes.pSmall),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  final String userName;

  const _DrawerHeader({required this.userName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pMedium,
        AppSizes.pMedium,
        AppSizes.pSmall,
        AppSizes.pMedium,
      ),
      color: AppColors.primary,
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo/Minimal_Rafad_Burgundy_Logo_Mark.png',
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: AppSizes.pSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'مرحباً بك في رَفَد',
                  textAlign: TextAlign.right,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  userName,
                  textAlign: TextAlign.right,
                  style: AppTypography.body.copyWith(
                    color: AppColors.secondary,
                    fontSize: 11,
                  ),
                ),
                Text(
                  'مساحة للعطاء والمشاركة',
                  textAlign: TextAlign.right,
                  style: AppTypography.body.copyWith(
                    color: AppColors.secondary,
                    fontSize: 9,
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

class _DrawerItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool destructive;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.label,
    required this.icon,
    this.selected = false,
    this.destructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pSmall),
      child: Material(
        color: selected ? AppColors.secondary.withValues(alpha: 0.55) : null,
        borderRadius: BorderRadius.circular(AppSizes.rSmall),
        child: ListTile(
          dense: true,
          visualDensity: const VisualDensity(vertical: -1),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.pSmall,
          ),
          leading: Icon(icon, size: 20, color: color),
          title: Text(
            label,
            textAlign: TextAlign.right,
            style: AppTypography.body.copyWith(
              color: color,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
