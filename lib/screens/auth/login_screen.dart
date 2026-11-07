import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';
import 'package:aoun/screens/core/theme/app_typography.dart';
import 'package:aoun/screens/core/utils/helpers.dart';
import 'package:aoun/screens/core/utils/validators.dart';
import 'package:aoun/screens/auth/auth_background.dart';
import 'package:aoun/screens/auth/auth_button.dart';
import 'package:aoun/screens/auth/auth_header.dart';
import 'package:aoun/screens/auth/auth_text_field.dart';
import 'package:aoun/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Helpers.hideKeyboard(context);
    setState(() => _isLoading = true);
    try {
      await AuthService().signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      String message = 'حدث خطأ أثناء تسجيل الدخول';
      if (e is FirebaseAuthException) {
        if (e.code == 'user-not-found' ||
            e.code == 'wrong-password' ||
            e.code == 'invalid-credential') {
          message = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
        } else if (e.code == 'invalid-email') {
          message = 'البريد الإلكتروني المدخل غير صالح.';
        } else if (e.code == 'too-many-requests') {
          message = 'تم حظر الطلبات مؤقتاً لكثرة المحاولات الخاطئة. يرجى المحاولة لاحقاً.';
        } else if (e.message != null && e.message!.isNotEmpty) {
          message = e.message!;
        }
      } else {
        final errStr = e.toString();
        if (errStr.contains('unusual activity') ||
            errStr.contains('blocked all requests') ||
            errStr.contains('too-many-requests')) {
          message = 'تم حظر الطلبات مؤقتاً لكثرة المحاولات الخاطئة. يرجى المحاولة لاحقاً.';
        } else if (errStr.contains('wrong-password') ||
            errStr.contains('invalid-credential') ||
            errStr.contains('user-not-found')) {
          message = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
        } else {
          message = errStr;
        }
      }
      if (mounted) Helpers.showSnackBar(context, message, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AuthBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 2, 24, 16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 18,
                        maxWidth: AppSizes.authContentMaxWidth,
                      ),
                      child: Transform.translate(
                        offset: const Offset(0, -8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AuthHeader(showLogo: true),
                            const SizedBox(height: AppSizes.pLarge + 30),
                            Text(
                              'تسجيل الدخول',
                              textAlign: TextAlign.center,
                              style: AppTypography.h1.copyWith(
                                color: AppColors.secondary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'أهلاً بعودتك، يسعدنا وجودك مجدداً',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySecondary.copyWith(
                                color: AppColors.secondary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: AppSizes.pMedium),
                            const Divider(color: AppColors.dark, height: 2),
                            const SizedBox(height: AppSizes.pMedium),
                            AuthTextField(
                              controller: _emailController,
                              label: 'البريد الإلكتروني أو رقم الهاتف',
                              icon: Icons.mail_outline,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                final input = value?.trim() ?? '';
                                if (input.isEmpty) {
                                  return 'أدخل البريد الإلكتروني أو رقم الهاتف';
                                }
                                if (input.contains('@')) {
                                  return Validators.validateEmail(input);
                                }
                                if (input.length < 7) {
                                  return 'أدخل رقم هاتف صحيح';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 2),
                            AuthTextField(
                              controller: _passwordController,
                              label: 'كلمة المرور',
                              icon: Icons.lock_outline,
                              obscureText: _obscurePassword,
                              onToggleVisibility: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              textInputAction: TextInputAction.done,
                              validator: Validators.validatePassword,
                            ),
                            const SizedBox(height: AppSizes.pSmall),
                            Center(
                              child: SizedBox(
                                width: 150,
                                child: AuthButton(
                                  label: 'متابعة',
                                  onPressed: _continue,
                                  isLoading: _isLoading,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSizes.pMedium),
                            const Divider(color: AppColors.dark, height: 2),
                            Align(
                              alignment: Alignment.center,
                              child: TextButton(
                                onPressed: () =>
                                    Navigator.pushNamed(context, '/signup'),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSizes.pSmall,
                                    vertical: 2,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'ليس لديك حساب؟ إنشاء حساب',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
