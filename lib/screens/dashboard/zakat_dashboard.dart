import 'package:flutter/material.dart';

import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/dashboard/shared/dashboard_background.dart';
import 'package:aoun/screens/dashboard/shared/dashboard_constants.dart';
import 'package:aoun/screens/dashboard/shared/dashboard_widgets.dart';

class ZakatDashboard extends StatelessWidget {
  const ZakatDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: DashboardBackground(
          bottomShapeOnLeft: false,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardHeader(
                    title: 'مرحبا بك في رَفد',
                    subtitle: 'لوحة لجنة الزكاة',
                    onNotificationsPressed: () =>
                        showDashboardPlaceholder(context, 'الإشعارات'),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DashboardConstants.pageHorizontalPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        const DashboardSectionTitle(
                          title: 'معلومات لجنة الزكاة',
                        ),
                        const SizedBox(height: 8),
                        const DashboardInfoCard(
                          organizationName: 'لجنة زكاة رفد الخيرية',
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: const [
                            Expanded(
                              child: DashboardStatCard(
                                label: 'الطلبات الجديدة',
                                icon: Icons.note_add_outlined,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: DashboardStatCard(
                                label: 'قيد المراجعة',
                                icon: Icons.schedule_rounded,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Center(
                          child: SizedBox(
                            width: 160,
                            child: DashboardStatCard(
                              label: 'الطلبات المكتملة',
                              icon: Icons.task_alt_rounded,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const DashboardSectionTitle(title: 'الإشعارات'),
                        const SizedBox(height: 8),
                        DashboardListCard(
                          title: 'قائمة الإشعارات',
                          subtitle: 'آخر التنبيهات والتحديثات',
                          onTap: () => showDashboardPlaceholder(
                            context,
                            'قائمة الإشعارات',
                          ),
                        ),
                        const SizedBox(height: 20),
                        DashboardQuickAccessCard(
                          items: [
                            DashboardMenuItem(
                              label: 'طلبات اللجنة',
                              icon: Icons.assignment_outlined,
                              onTap: () => showDashboardPlaceholder(
                                context,
                                'طلبات اللجنة',
                              ),
                            ),
                            DashboardMenuItem(
                              label: 'الهوية الرقمية',
                              icon: Icons.verified_user_outlined,
                              onTap: () => showDashboardPlaceholder(
                                context,
                                'الهوية الرقمية',
                              ),
                            ),
                            DashboardMenuItem(
                              label: 'ترخيص جمع التبرعات الرقمي',
                              icon: Icons.description_outlined,
                              onTap: () => showDashboardPlaceholder(
                                context,
                                'ترخيص جمع التبرعات الرقمي',
                              ),
                            ),
                            DashboardMenuItem(
                              label: 'إعدادات الحساب',
                              icon: Icons.settings_outlined,
                              onTap: () => showDashboardPlaceholder(
                                context,
                                'إعدادات الحساب',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const DashboardFooter(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}