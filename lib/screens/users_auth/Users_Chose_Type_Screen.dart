import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';
import 'package:aoun/screens/users_auth/auth/login_screen.dart';
import 'package:aoun/screens/users_auth/auth/entity_register_screen.dart';
import 'package:aoun/screens/users_auth/Zakat_Charity_login_screen.dart';
import 'package:aoun/services/auth_service.dart';

class UsersChoseTypeScreen extends StatelessWidget {
  const UsersChoseTypeScreen({super.key});

  static const List<_RoleOption> _options = [
    _RoleOption(
      role: AuthService.userRole,
      title: 'مستخدم',
      description: 'إدارة حسابك واستخدام خدمات رفد',
      icon: Icons.person_outline_rounded,
    ),
    _RoleOption(
      role: AuthService.charityRole,
      title: 'جمعية خيرية',
      description: 'إدارة خدمات الجمعية وطلبات المستفيدين',
      icon: Icons.account_balance_outlined,
    ),
    _RoleOption(
      role: AuthService.zakatRole,
      title: 'لجنة زكاة',
      description: 'إدارة خدمات اللجنة والحالات المستفيدة',
      icon: Icons.mosque_outlined,
    ),
  ];

  void _openLogin(BuildContext context, String role) {
    final loginScreen = role == AuthService.userRole
        ? const LoginScreen()
        : EntityLoginScreen(
            isZakat: role == AuthService.zakatRole,
            onRegisterTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EntityRegisterScreen(
                    isZakat: role == AuthService.zakatRole,
                  ),
                ),
              );
            },
          );
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => loginScreen));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.typeSelectionBackground,
        body: Stack(
          children: [
            const _CornerDecoration(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 680;

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.typeSelectionHorizontalInset,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                SizedBox(height: compact ? 8 : 20),
                                const _WelcomeHeader(),
                                SizedBox(height: compact ? 18 : 28),
                                for (
                                  var index = 0;
                                  index < _options.length;
                                  index++
                                ) ...[
                                  _RoleOptionCard(
                                    option: _options[index],
                                    onTap: () => _openLogin(
                                      context,
                                      _options[index].role,
                                    ),
                                  ),
                                  if (index < _options.length - 1)
                                    const SizedBox(
                                      height: AppSizes.typeSelectionCardSpacing,
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.typeSelectionCardBorder,
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 8, bottom: 3),
                          child: Text(
                            'اختر نوع الحساب المناسب للمتابعة',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.borderColor,
                              fontSize: AppSizes.typeSelectionFooterSize,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: AppSizes.typeSelectionLogoSize,
          height: AppSizes.typeSelectionLogoSize,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.typeSelectionLogoBackground,
            borderRadius: BorderRadius.circular(
              AppSizes.typeSelectionLogoRadius,
            ),
          ),
          child: Image.asset(
            'assets/images/logo/Burgundy_and_Beige_Flow_Emblem.png',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'مرحبا بك في رفد',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'اختر نوع الحساب للمتابعة',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.borderColor,
            fontSize: AppSizes.typeSelectionDescriptionSize,
          ),
        ),
      ],
    );
  }
}

class _RoleOption {
  const _RoleOption({
    required this.role,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String role;
  final String title;
  final String description;
  final IconData icon;
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({required this.option, required this.onTap});

  final _RoleOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${option.title}. ${option.description}',
      child: Material(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.typeSelectionCardRadius),
        child: InkWell(
          key: ValueKey<String>('account-type-${option.role}'),
          borderRadius: BorderRadius.circular(AppSizes.typeSelectionCardRadius),
          onTap: onTap,
          child: Container(
            height: AppSizes.typeSelectionCardHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                AppSizes.typeSelectionCardRadius,
              ),
              border: Border.all(
                color: AppColors.typeSelectionCardBorder,
                width: 1,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 10,
                  top: 8,
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                    size: AppSizes.typeSelectionIconSize,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        option.icon,
                        color: AppColors.primary,
                        size: AppSizes.typeSelectionIconSize,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        option.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: AppSizes.typeSelectionTitleSize,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        option.description,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.borderColor,
                          fontSize: AppSizes.typeSelectionDescriptionSize,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerDecoration extends StatelessWidget {
  const _CornerDecoration();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [
        Positioned(
          top: -50,
          left: -48,
          child: _Circle(size: 125, color: AppColors.mutedMauve),
        ),
        Positioned(
          right: -56,
          bottom: -44,
          child: _Circle(size: 150, color: AppColors.softBlobBeige),
        ),
      ],
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
