import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';

class AuthButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double height;
  final IconData? icon;
  final bool outlined;

  const AuthButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 56,
    this.icon,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.primary;
    final txtColor = textColor ?? Colors.white;

    if (outlined) {
      return SizedBox(
        width: width,
        height: height,
        child: OutlinedButton.icon(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: bgColor, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24),
          ),
          icon: _buildIcon(bgColor),
          label: _buildLabel(bgColor),
        ),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: txtColor,
          disabledBackgroundColor: AppColors.greyLight,
          disabledForegroundColor: AppColors.textSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          elevation: 2,
        ),
        icon: _buildIcon(txtColor),
        label: _buildLabel(txtColor),
      ),
    );
  }

  Widget _buildIcon(Color color) {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }

    if (icon != null) {
      return Icon(icon, size: 20, color: color);
    }

    return const SizedBox.shrink();
  }

  Widget _buildLabel(Color color) {
    return Text(
      isLoading ? 'Please wait...' : text,
      style: AppFonts.bodyLarge.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // Factory constructors for common button types
  factory AuthButton.primary({
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    double? width,
    IconData? icon,
  }) {
    return AuthButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      width: width,
      icon: icon,
      backgroundColor: AppColors.primary,
    );
  }

  factory AuthButton.secondary({
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    double? width,
    IconData? icon,
  }) {
    return AuthButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      width: width,
      icon: icon,
      backgroundColor: AppColors.secondary,
    );
  }

  factory AuthButton.outlined({
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    double? width,
    Color? color,
    IconData? icon,
  }) {
    return AuthButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      width: width,
      icon: icon,
      backgroundColor: color ?? AppColors.primary,
      outlined: true,
    );
  }

  factory AuthButton.patient({
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    double? width,
    IconData? icon,
  }) {
    return AuthButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      width: width,
      icon: icon,
      backgroundColor: AppColors.patient,
    );
  }

  factory AuthButton.doctor({
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    double? width,
    IconData? icon,
  }) {
    return AuthButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      width: width,
      icon: icon,
      backgroundColor: AppColors.doctor,
    );
  }

  factory AuthButton.admin({
    required String text,
    VoidCallback? onPressed,
    bool isLoading = false,
    double? width,
    IconData? icon,
  }) {
    return AuthButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      width: width,
      icon: icon,
      backgroundColor: AppColors.admin,
    );
  }
}
