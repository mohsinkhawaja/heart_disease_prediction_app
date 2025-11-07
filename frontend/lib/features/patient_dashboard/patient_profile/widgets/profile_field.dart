import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_fonts.dart';

class ProfileField extends StatelessWidget {
  final String label;
  final String value;
  final TextEditingController? controller;
  final bool isEditing;
  final IconData? icon;
  final TextInputType keyboardType;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const ProfileField({
    super.key,
    required this.label,
    required this.value,
    this.controller,
    this.isEditing = false,
    this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.labelMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        if (isEditing && controller != null)
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            inputFormatters: inputFormatters,
            validator: validator,
            style: AppFonts.bodyLarge.copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(
              prefixIcon:
                  icon != null
                      ? Icon(icon, color: AppColors.textSecondary, size: 20)
                      : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
              color: AppColors.background,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.textSecondary, size: 20),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    value.isEmpty ? 'Not specified' : value,
                    style: AppFonts.bodyLarge.copyWith(
                      color:
                          value.isEmpty
                              ? AppColors.textLight
                              : AppColors.textPrimary,
                      fontStyle:
                          value.isEmpty ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Factory constructors for specific field types
  factory ProfileField.name({
    required String value,
    TextEditingController? controller,
    bool isEditing = false,
  }) {
    return ProfileField(
      label: 'Full Name',
      value: value,
      controller: controller,
      isEditing: isEditing,
      icon: Icons.person_outline,
    );
  }

  factory ProfileField.email({
    required String value,
    TextEditingController? controller,
    bool isEditing = false,
  }) {
    return ProfileField(
      label: 'Email',
      value: value,
      controller: controller,
      isEditing: isEditing,
      icon: Icons.email_outlined,
      keyboardType: TextInputType.emailAddress,
    );
  }

  factory ProfileField.phone({
    required String value,
    TextEditingController? controller,
    bool isEditing = false,
  }) {
    return ProfileField(
      label: 'Phone Number',
      value: value,
      controller: controller,
      isEditing: isEditing,
      icon: Icons.phone_outlined,
      keyboardType: TextInputType.phone,
    );
  }

  factory ProfileField.age({
    required String value,
    TextEditingController? controller,
    bool isEditing = false,
  }) {
    return ProfileField(
      label: 'Age',
      value: value,
      controller: controller,
      isEditing: isEditing,
      icon: Icons.cake_outlined,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  factory ProfileField.multiline({
    required String label,
    required String value,
    TextEditingController? controller,
    bool isEditing = false,
    IconData? icon,
    int maxLines = 3,
  }) {
    return ProfileField(
      label: label,
      value: value,
      controller: controller,
      isEditing: isEditing,
      icon: icon,
      maxLines: maxLines,
    );
  }
}
