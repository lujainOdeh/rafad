import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';


class HomeDrawer extends StatelessWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.scaffoldBackground,
      child: Column(
        children: [
          // الهيدر العنابي العلوي
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 46, 18, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [AppColors.dark, AppColors.primary],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.volunteer_activism_rounded,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'مرحبًا بك في رفد',
                            style: TextStyle(
                              color: AppColors.textLight,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'مساحة للعطاء والمشاركة',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: AppColors.accentGold, thickness: 0.7),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'معًا نصنع أثرًا أجمل',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // عنصر "الرئيسية" المميز بحد ذهبي جانبي
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const ListTile(
              leading: Icon(Icons.home_outlined, color: AppColors.dark),
              title: Text(
                'الرئيسية',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              trailing: SizedBox(
                width: 4,
                height: 28,
                child: ColoredBox(color: AppColors.accentGold),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              children: const [
                _DrawerTile(icon: Icons.person_outline, title: 'الملف الشخصي'),
                _DrawerTile(icon: Icons.account_balance, title: 'الجمعيات الخيرية'),
                _DrawerTile(icon: Icons.mosque, title: 'لجان الزكاة'),
                _DrawerTile(icon: Icons.volunteer_activism, title: 'الحملات'),
                _DrawerTile(icon: Icons.volunteer_activism_outlined, title: 'التبرع'),
                _DrawerTile(icon: Icons.handshake_outlined, title: 'الاستعارة'),
                Divider(color: AppColors.accentGold, thickness: 0.7),
                _DrawerTile(icon: Icons.campaign, title: 'بحاجة لمساعدة؟'),
                _DrawerTile(icon: Icons.settings_outlined, title: 'الاعدادات'),
                _DrawerTile(icon: Icons.chat_bubble_outline, title: 'الملاحظات'),
                _DrawerTile(icon: Icons.info_outline, title: 'حول التطبيق'),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 18, right: 20),
            child: Row(
              children: [
                Icon(Icons.logout, color: AppColors.primary, size: 20),
                SizedBox(width: 10),
                Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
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

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;

  const _DrawerTile({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.mutedMauve, size: 21),
      title: Text(
        title,
        style: const TextStyle(color: AppColors.mutedMauve, fontSize: 13.5),
      ),
    );
  }
}