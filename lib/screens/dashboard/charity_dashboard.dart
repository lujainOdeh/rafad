import 'package:flutter/material.dart';

import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/dashboard/shared/dashboard_background.dart';
import 'package:aoun/screens/dashboard/shared/dashboard_constants.dart';
import 'package:aoun/screens/dashboard/shared/dashboard_widgets.dart';

class CharityDashboard extends StatelessWidget {
  const CharityDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: DashboardBackground(
          bottomShapeOnLeft: true,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DashboardHeader(
                    title: 'مرحبا بك في رَفد',
                    subtitle: 'لوحة الجمعية الخيرية',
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
                        const DashboardSectionTitle(title: 'معلومات الجمعية'),
                        const SizedBox(height: 8),
                        const DashboardInfoCard(
                          organizationName: 'جمعية رفد الخيرية',
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: const [
                            Expanded(
                              child: DashboardStatCard(
                                label: 'طلبات المستفيدين',
                                icon: Icons.groups_2_outlined,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: DashboardStatCard(
                                label: 'طلبات الأجهزة',
                                icon: Icons.devices_outlined,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: const [
                            Expanded(
                              child: DashboardStatCard(
                                label: 'التبرعات الواردة',
                                icon: Icons.volunteer_activism_outlined,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: DashboardStatCard(
                                label: 'المتبرعين',
                                icon: Icons.person_add_alt_outlined,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        DashboardSectionTitle(
                          title: 'الطلبات الجديدة',
                          onSeeAll: () => showDashboardPlaceholder(
                            context,
                            'الطلبات الجديدة',
                          ),
                        ),
                        const SizedBox(height: 8),
                        DashboardListCard(
                          title: 'قائمة الطلبات الجديدة',
                          subtitle: 'طلبات بانتظار المراجعة',
                          onTap: () => showDashboardPlaceholder(
                            context,
                            'قائمة الطلبات الجديدة',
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
                              label: 'طلبات المستفيدين',
                              icon: Icons.groups_2_outlined,
                              onTap: () => showDashboardPlaceholder(
                                context,
                                'طلبات المستفيدين',
                              ),
                            ),
                            DashboardMenuItem(
                              label: 'مراجعة طلبات الأجهزة',
                              icon: Icons.devices_outlined,
                              onTap: () => showDashboardPlaceholder(
                                context,
                                'مراجعة طلبات الأجهزة',
                              ),
                            ),
                            DashboardMenuItem(
                              label: 'التبرعات الواردة',
                              icon: Icons.volunteer_activism_outlined,
                              onTap: () => showDashboardPlaceholder(
                                context,
                                'التبرعات الواردة',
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