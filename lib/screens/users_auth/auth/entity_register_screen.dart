import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/utils/helpers.dart';
import 'package:aoun/screens/users_auth/auth_shared_widgets.dart';
import 'package:aoun/services/auth_service.dart';

class EntityRegisterScreen extends StatefulWidget {
  final bool isZakat;

  const EntityRegisterScreen({super.key, required this.isZakat});

  @override
  State<EntityRegisterScreen> createState() => _EntityRegisterScreenState();
}

class _EntityRegisterScreenState extends State<EntityRegisterScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    for (final controller in [
      _firstNameController,
      _lastNameController,
      _phoneController,
      _emailController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _validationError() {
    return AuthService.validateRegistrationName(_firstNameController.text) ??
        AuthService.validateRegistrationName(_lastNameController.text) ??
        AuthService.validatePhone(_phoneController.text) ??
        AuthService.validateLoginIdentifier(_emailController.text) ??
        AuthService.validatePassword(_passwordController.text) ??
        AuthService.validatePasswordConfirmation(
          _confirmPasswordController.text,
          _passwordController.text,
        );
  }

  void _continue() {
    final error = _validationError();
    if (error != null) {
      Helpers.showSnackBar(context, error, isError: true);
      return;
    }

    Helpers.hideKeyboard(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'تم التحقق من البيانات. التسجيل الإلكتروني غير متاح حالياً.',
        ),
        backgroundColor: AppColors.dark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entityIcon = widget.isZakat ? Icons.mosque : Icons.account_balance;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CornerCirclesBackground(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(26),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              child: Column(
                children: [
                  SizedBox(
                    height: 72,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.borderColor,
                                width: 1.2,
                              ),
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              tooltip: 'رجوع',
                              icon: const Icon(
                                Icons.arrow_back,
                                size: 18,
                                color: AppColors.borderColor,
                              ),
                              onPressed: () => Navigator.maybePop(context),
                            ),
                          ),
                        ),
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.dark,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.dark.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            entityIcon,
                            color: AppColors.textLight,
                            size: 36,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'إنشاء حساب',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'أهلاً، يسعدنا وجودك',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.borderColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.borderColor, thickness: 0.8),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: RafadInputField(
                          hint: 'الاسم الأول',
                          prefixIcon: Icons.person_outline,
                          controller: _firstNameController,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RafadInputField(
                          hint: 'الاسم الأخير',
                          prefixIcon: Icons.person_outline,
                          controller: _lastNameController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  RafadInputField(
                    hint: 'رقم الهاتف',
                    prefixIcon: Icons.phone_outlined,
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 10),
                  RafadInputField(
                    hint: 'البريد الإلكتروني أو رقم الهاتف',
                    prefixIcon: Icons.mail_outline,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 10),
                  RafadInputField(
                    hint: 'كلمة المرور',
                    prefixIcon: Icons.lock_outline,
                    controller: _passwordController,
                    isPassword: true,
                    obscureText: _obscurePassword,
                    onToggleObscure: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  const SizedBox(height: 10),
                  RafadInputField(
                    hint: 'تأكيد كلمة المرور',
                    prefixIcon: Icons.lock_outline,
                    controller: _confirmPasswordController,
                    isPassword: true,
                    obscureText: _obscureConfirmation,
                    onToggleObscure: () {
                      setState(
                        () => _obscureConfirmation = !_obscureConfirmation,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  RafadPrimaryButton(text: 'متابعة', onPressed: _continue),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
