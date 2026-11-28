import 'package:flutter/material.dart';
import 'package:aoun/screens/core/theme/app_colors.dart';
import 'package:aoun/screens/core/theme/app_sizes.dart';

double authUiScale(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return (width / AppSizes.authReferenceWidth).clamp(0.49, 1.0).toDouble();
}

class CornerCirclesBackground extends StatelessWidget {
  final Widget child;
  final Color topLeftColor;
  final Color bottomRightColor;
  final Color backgroundColor;

  const CornerCirclesBackground({
    super.key,
    required this.child,
    this.topLeftColor = AppColors.softBlobBeige,
    this.bottomRightColor = AppColors.mutedMauve,
    this.backgroundColor = AppColors.scaffoldBackground,
  });

  @override
  Widget build(BuildContext context) {
    final scale = authUiScale(context);
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // دائرة علوية يسار
          Positioned(
            top: -AppSizes.authCornerTopInset * scale,
            left: -AppSizes.authCornerHorizontalInset * scale,
            child: Container(
              width: AppSizes.authCornerCircleSize * scale,
              height: AppSizes.authCornerCircleSize * scale,
              decoration: BoxDecoration(
                color: topLeftColor.withValues(alpha: 0.75),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // دائرة سفلية يمين
          Positioned(
            bottom: -AppSizes.authCornerBottomInset * scale,
            right: -AppSizes.authCornerHorizontalInset * scale,
            child: Container(
              width: AppSizes.authCornerCircleSize * scale,
              height: AppSizes.authCornerCircleSize * scale,
              decoration: BoxDecoration(
                color: bottomRightColor.withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class RafadInputField extends StatelessWidget {
  final String hint;
  final IconData prefixIcon;
  final bool isPassword;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final TextEditingController? controller;
  final TextInputType keyboardType;

  const RafadInputField({
    super.key,
    required this.hint,
    required this.prefixIcon,
    this.isPassword = false,
    this.obscureText = false,
    this.onToggleObscure,
    this.controller,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    final scale = authUiScale(context);
    final fieldHeight = AppSizes.authFieldHeight * scale;
    return Container(
      height: fieldHeight,
      decoration: BoxDecoration(
        color: AppColors.authFieldBackground.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppSizes.authFieldRadius * scale),
        border: Border.all(color: AppColors.borderColor, width: 0.8 * scale),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: isPassword ? obscureText : false,
        textAlign: TextAlign.right,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(color: AppColors.textPrimary)
            .copyWith(fontSize: AppSizes.authFieldTextSize * scale),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: AppColors.borderColor,
            fontSize: AppSizes.authFieldTextSize * scale,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: AppSizes.authFieldHorizontalPadding * scale,
            vertical: 8 * scale,
          ),
          prefixIconConstraints: BoxConstraints(
            minWidth: fieldHeight,
            minHeight: fieldHeight,
          ),
          suffixIconConstraints: BoxConstraints(
            minWidth: fieldHeight,
            minHeight: fieldHeight,
          ),
          prefixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscureText
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.primary,
                    size: AppSizes.authFieldIconSize * scale,
                  ),
                  onPressed: onToggleObscure,
                )
              : null,
          suffixIcon: Icon(
            prefixIcon,
            color: AppColors.primary,
            size: AppSizes.authFieldIconSize * scale,
          ),
        ),
      ),
    );
  }
}

class RafadPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const RafadPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scale = authUiScale(context);
    return SizedBox(
      width: AppSizes.authButtonWidth * scale,
      height: AppSizes.authButtonHeight * scale,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.dark,
          foregroundColor: AppColors.textLight,
          elevation: 4,
          shadowColor: AppColors.dark.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppSizes.authButtonRadius * scale,
            ),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: AppSizes.authButtonTextSize * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
