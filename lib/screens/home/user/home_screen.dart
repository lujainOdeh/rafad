import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';
import 'package:aoun/screens/core/theme/app_typography.dart';
import 'package:aoun/screens/home/user/home_components.dart';
import 'package:aoun/screens/home/user/home_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  int _selectedIndex = 0;
  int _selectedDrawerIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  void _selectDestination(int index) {
    Navigator.pop(context);
    setState(() {
      _selectedDrawerIndex = index;
      if (index == 0 || index == 1) {
        _selectedIndex = 0;
      } else if (index == 5) {
        _selectedIndex = 1;
      } else if (index == 6) {
        _selectedIndex = 2;
      } else if (index == 8) {
        _selectedIndex = 3;
      }
    });
    if (index != 0) {
      const drawerLabels = [
        'الرئيسية',
        'الملف الشخصي',
        'الجمعيات الخيرية',
        'لجان الزكاة',
        'الحملات',
        'التبرع',
        'الاستعارة',
        'بحاجة لمساعدة؟',
        'الإعدادات',
        'الملاحظات',
        'حول التطبيق',
      ];
      _showPlaceholder(drawerLabels[index]);
    }
  }

  void _showPlaceholder(String destination) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$destination قيد التنفيذ',
          textDirection: TextDirection.rtl,
          style: AppTypography.body.copyWith(color: AppColors.textLight),
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  String _bottomNavLabel(int index) {
    const labels = ['الملف الشخصي', 'التبرع', 'الاستعارة', 'الإعدادات'];
    return labels[index];
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        drawer: HomeDrawer(
          userName:
              FirebaseAuth.instance.currentUser?.displayName ?? 'مستخدم رَفَد',
          selectedIndex: _selectedDrawerIndex,
          onDestinationSelected: _selectDestination,
          onSignOut: () => _signOut(context),
        ),
        body: SafeArea(
          child: HomeBackground(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = constraints.maxWidth > 420
                    ? (constraints.maxWidth - 390) / 2
                    : AppSizes.pMedium;
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    AppSizes.pSmall,
                    horizontalPadding,
                    AppSizes.pSmall,
                  ),
                  child: Column(
                    children: [
                      Builder(
                        builder: (scaffoldContext) => HomeHeader(
                          onMenuPressed: () =>
                              Scaffold.of(scaffoldContext).openDrawer(),
                          onNotificationsPressed: () =>
                              _showPlaceholder('الإشعارات'),
                        ),
                      ),
                      const SizedBox(height: AppSizes.pMedium),
                      HomeSearchField(controller: _searchController),
                      const SizedBox(height: AppSizes.pLarge),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'الخدمات',
                          style: AppTypography.h1.copyWith(fontSize: 18),
                        ),
                      ),
                      const SizedBox(height: AppSizes.pSmall),
                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSizes.pMedium,
                          mainAxisSpacing: AppSizes.pMedium,
                          childAspectRatio: 1.18,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.pMedium,
                            vertical: AppSizes.pSmall,
                          ),
                          children: [
                            ServiceCard(
                              title: 'الجمعيات الخيرية',
                              icon: Icons.account_balance_outlined,
                              onTap: () => _showPlaceholder('الجمعيات الخيرية'),
                            ),
                            ServiceCard(
                              title: 'بحاجة لمساعدة؟',
                              icon: Icons.support_agent_outlined,
                              onTap: () => _showPlaceholder('بحاجة لمساعدة؟'),
                            ),
                            ServiceCard(
                              title: 'لجان الزكاة',
                              icon: Icons.volunteer_activism_outlined,
                              onTap: () => _showPlaceholder('لجان الزكاة'),
                            ),
                            ServiceCard(
                              title: 'الحملات',
                              icon: Icons.favorite_border_rounded,
                              onTap: () => _showPlaceholder('الحملات'),
                            ),
                          ],
                        ),
                      ),
                      HomeBottomNavigation(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (index) {
                          setState(() => _selectedIndex = index);
                          if (index != 0) {
                            _showPlaceholder(_bottomNavLabel(index));
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
