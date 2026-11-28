import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/home/home_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedNavIndex = 2; // 2 = الرئيسية (المنتصف)

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.scaffoldBackground,
        endDrawer: const HomeDrawer(),
        body: Stack(
          children: [
            // زخرفة خلفية ناعمة في الأعلى والأسفل
            Positioned(
              top: -40,
              right: -30,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(90),
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                child: Column(
                  children: [
                    // شريط علوي: قائمة + إشعارات
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.menu, color: AppColors.dark, size: 26),
                          onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
                        ),
                        IconButton(
                          icon: const Icon(Icons.notifications_none, color: AppColors.dark, size: 26),
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // شعار رفد
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.volunteer_activism_rounded,
                        size: 44,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'رَفد',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Text(
                      'rafad',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.borderColor,
                      ),
                    ),
                    const SizedBox(height: 18),
                    // حقل البحث
                    Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(23),
                        border: Border.all(color: AppColors.borderColor, width: 1.1),
                      ),
                      child: const TextField(
                        textAlign: TextAlign.right,
                        decoration: InputDecoration(
                          hintText: 'ابحث عن جهاز أو طلب',
                          hintStyle: TextStyle(color: AppColors.borderColor, fontSize: 13),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          suffixIcon: Icon(Icons.search, color: AppColors.dark, size: 22),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    // شبكة الكروت الأربعة
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.05,
                      children: const [
                        _HomeActionCard(
                          title: 'الجمعيات الخيرية',
                          icon: Icons.account_balance,
                        ),
                        _HomeActionCard(
                          title: 'بحاجة لمساعدة؟',
                          icon: Icons.campaign,
                        ),
                        _HomeActionCard(
                          title: 'لجان الزكاة',
                          icon: Icons.mosque,
                        ),
                        _HomeActionCard(
                          title: 'الحملات',
                          icon: Icons.volunteer_activism,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // شريط التنقل السفلي العائم مع زر الرئيسية الدائري
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: _FloatingBottomBar(
                currentIndex: _selectedNavIndex,
                onTap: (i) => setState(() => _selectedNavIndex = i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeActionCard extends StatelessWidget {
  final String title;
  final IconData icon;

  const _HomeActionCard({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.secondary, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: AppColors.dark),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _FloatingBottomBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.dark.withValues(alpha: 0.14),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.person_outline, label: 'الملف الشخصي', onTap: () => onTap(0)),
                _NavItem(icon: Icons.volunteer_activism_outlined, label: 'التبرع', onTap: () => onTap(1)),
                const SizedBox(width: 54),
                _NavItem(icon: Icons.handshake_outlined, label: 'الاستعارة', onTap: () => onTap(3)),
                _NavItem(icon: Icons.settings_outlined, label: 'الإعدادات', onTap: () => onTap(4)),
              ],
            ),
          ),
          Positioned(
            top: 0,
            child: GestureDetector(
              onTap: () => onTap(2),
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.dark,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.scaffoldBackground, width: 4),
                ),
                child: const Icon(Icons.home_outlined, color: AppColors.textLight, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: AppColors.dark),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 9.5, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}