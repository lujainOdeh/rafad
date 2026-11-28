import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/users_auth/auth_shared_widgets.dart';


class EntityLoginScreen extends StatefulWidget {
  final bool isZakat;
  final VoidCallback? onRegisterTap;

  const EntityLoginScreen({
    super.key,
    this.isZakat = true,
    this.onRegisterTap,
  });

  @override
  State<EntityLoginScreen> createState() => _EntityLoginScreenState();
}

class _EntityLoginScreenState extends State<EntityLoginScreen> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final title = widget.isZakat
        ? 'تسجيل دخول لجنة الزكاة'
        : 'تسجيل دخول الجمعية الخيرية';
    final icon = widget.isZakat ? Icons.mosque : Icons.account_balance;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CornerCirclesBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderColor, width: 1.2),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.arrow_forward, size: 18, color: AppColors.borderColor),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              // أيقونة الجهة في مربع عنابي غامق
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.dark,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.dark.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: AppColors.textLight, size: 38),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'أهلًا بكم في بوابة الجهات التابعة لرفد',
                style: TextStyle(fontSize: 13, color: AppColors.borderColor),
              ),
              const SizedBox(height: 28),
              const RafadInputField(
                hint: 'البريد الالكتروني او رقم الهاتف',
                prefixIcon: Icons.mail_outline,
              ),
              const SizedBox(height: 14),
              RafadInputField(
                hint: 'كلمة المرور',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                obscureText: _obscurePassword,
                onToggleObscure: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {},
                  child: const Text(
                    'هل نسيت كلمة المرور؟',
                    style: TextStyle(fontSize: 12, color: AppColors.borderColor),
                  ),
                ),
              ),
              const Divider(color: AppColors.borderColor, thickness: 0.8),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'ليس لديك حساب؟ ',
                    style: TextStyle(fontSize: 12.5, color: AppColors.borderColor),
                  ),
                  GestureDetector(
                    onTap: widget.onRegisterTap,
                    child: const Text(
                      'إنشاء حساب',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.linkBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              RafadPrimaryButton(
                text: 'متابعة',
                onPressed: () {},
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}