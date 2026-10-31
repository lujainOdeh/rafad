import 'package:dropdown_button2/dropdown_button2.dart'; // تم إضافة هذه المكتبة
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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _isLoading = false;
  String? _selectedRole;

  static const _roleOptions = <String, String>{
    'user': 'مستخدم',
    'charity': 'جمعية خيرية',
    'zakat_committee': 'لجان الزكاة',
  };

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

  Future<void> _continue() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Helpers.hideKeyboard(context);
    setState(() => _isLoading = true);
    try {
      await AuthService().signUpWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName:
            '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}',
        phone: _phoneController.text.trim(),
        role: _selectedRole!,
      );
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      String message = 'حدث خطأ أثناء إنشاء الحساب';
      if (e is FirebaseAuthException) {
        if (e.code == 'weak-password') {
          message =
              'كلمة المرور يجب أن تكون 8 أحرف على الأقل، وتحتوي على حرف كبير واحد على الأقل، ورقم واحد على الأقل، وحرف خاص واحد على الأقل.';
        } else if (e.code == 'invalid-email') {
          message = 'البريد الإلكتروني المدخل غير صالح.';
        } else if (e.code == 'email-already-in-use') {
          message = 'البريد الإلكتروني مستخدم بالفعل.';
        } else if (e.message != null && e.message!.isNotEmpty) {
          message = e.message!;
        }
      } else {
        message = e.toString();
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
            child: Form(
              key: _formKey,
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 2, 24, 16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 18,
                        maxWidth: AppSizes.authContentMaxWidth,
                      ),
                      child: Transform.translate(
                        offset: const Offset(0, -10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 60),
                            const AuthHeader(),
                            const SizedBox(height: 14),
                            Text(
                              'إنشاء حساب',
                              textAlign: TextAlign.center,
                              style: AppTypography.h1.copyWith(
                                color: AppColors.secondary,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'أهلاً، يسعدنا وجودك',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySecondary.copyWith(
                                color: AppColors.secondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Divider(color: AppColors.dark, height: 2),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: AuthTextField(
                                    controller: _firstNameController,
                                    label: 'الاسم الأول',
                                    icon: Icons.person_outline,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'أدخل الاسم'
                                            : null,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: AuthTextField(
                                    controller: _lastNameController,
                                    label: 'الاسم الأخير',
                                    icon: Icons.person_outline,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'أدخل الاسم'
                                            : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            AuthTextField(
                              controller: _phoneController,
                              label: 'رقم الهاتف',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              validator: (v) => v == null || v.trim().length < 7
                                  ? 'أدخل رقم هاتف صحيح'
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            
                            // ----- القائمة المنسدلة المعدلة -----
                            DropdownButtonFormField2<String>(
                              value: _selectedRole,
                              isExpanded: true,
                              iconStyleData: const IconStyleData(
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                              dropdownStyleData: DropdownStyleData(
                                maxHeight: 180,
                                elevation: 4,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(AppSizes.rSmall),
                                  color: AppColors.secondary,
                                ),
                                offset: const Offset(0, -10), // تعديل موقع القائمة المنسدلة (y) للأسفل
                              ),
                              decoration: InputDecoration(
                                labelText: 'نوع الحساب',
                                labelStyle: AppTypography.bodySecondary.copyWith(
                                  color: AppColors.textPrimary.withValues(
                                    alpha: 0.8,
                                  ),
                                  fontSize: 14,
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                                prefixIcon: const Icon(
                                  Icons.groups_outlined,
                                  color: AppColors.textPrimary,
                                  size: 15,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppSizes.rSmall),
                                  borderSide: const BorderSide(
                                    color: AppColors.textPrimary,
                                    width: 1.1,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppSizes.rSmall),
                                  borderSide: const BorderSide(
                                    color: AppColors.textPrimary,
                                    width: 1.1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppSizes.rSmall),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary,
                                    width: 1.5,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(AppSizes.rSmall),
                                  borderSide: BorderSide(
                                    color: Colors.red.shade700,
                                  ),
                                ),
                              ),
                              items: _roleOptions.entries
                                  .map(
                                    (entry) => DropdownMenuItem<String>(
                                      value: entry.key,
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          entry.value,
                                          style: AppTypography.body.copyWith(
                                            color: AppColors.textPrimary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (role) =>
                                  setState(() => _selectedRole = role),
                              validator: (role) =>
                                  role == null ? 'اختر نوع الحساب' : null,
                            ),
                            // ------------------------------------

                            const SizedBox(height: 20),
                            AuthTextField(
                              controller: _emailController,
                              label: 'البريد الإلكتروني',
                              icon: Icons.mail_outline,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (v) {
                                final value = v?.trim() ?? '';
                                if (value.isEmpty) {
                                  return 'أدخل البريد الإلكتروني';
                                }
                                return Validators.validateEmail(value);
                              },
                            ),
                            const SizedBox(height: 10),
                            AuthTextField(
                              controller: _passwordController,
                              label: 'كلمة المرور',
                              icon: Icons.lock_outline,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
                              onToggleVisibility: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              validator: Validators.validatePassword,
                            ),
                            const SizedBox(height: 10),
                            AuthTextField(
                              controller: _confirmPasswordController,
                              label: 'تأكيد كلمة المرور',
                              icon: Icons.lock_outline,
                              obscureText: _obscureConfirmation,
                              textInputAction: TextInputAction.done,
                              onToggleVisibility: () => setState(
                                () => _obscureConfirmation =
                                    !_obscureConfirmation,
                              ),
                              validator: (v) => v != _passwordController.text
                                  ? 'كلمتا المرور غير متطابقتين'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            AuthButton(
                              label: 'متابعة',
                              onPressed: _continue,
                              isLoading: _isLoading,
                            ),
                            const SizedBox(height: 12),
                            const Divider(color: AppColors.dark, height: 2),
                            const SizedBox(height: 20),
                            Center(
                              child: TextButton(
                                onPressed: () => Navigator.pushReplacementNamed(
                                  context,
                                  '/login',
                                ),
                                child: Text(
                                  'لديك حساب بالفعل؟ تسجيل الدخول',
                                  style: AppTypography.bodySecondary.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 14,
                                  ),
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