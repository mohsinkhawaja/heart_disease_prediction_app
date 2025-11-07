import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_fonts.dart';

class SpecializationDropdown extends StatefulWidget {
  final String label;
  final String? value;
  final Function(String?)? onChanged;
  final String? Function(String?)? validator;
  final Color? accentColor;

  const SpecializationDropdown({
    super.key,
    required this.label,
    this.value,
    this.onChanged,
    this.validator,
    this.accentColor,
  });

  @override
  State<SpecializationDropdown> createState() => _SpecializationDropdownState();
}

class _SpecializationDropdownState extends State<SpecializationDropdown> {
  final List<String> _specializations = [
    'Cardiology',
    'Cardiovascular Surgery',
    'Interventional Cardiology',
    'Cardiac Electrophysiology',
    'Pediatric Cardiology',
    'Cardiac Anesthesiology',
    'Cardiothoracic Surgery',
    'Vascular Surgery',
    'Internal Medicine',
    'Emergency Medicine',
    'Family Medicine',
    'General Practice',
    'Critical Care Medicine',
    'Pulmonology',
    'Nephrology',
    'Endocrinology',
    'Geriatric Medicine',
    'Sports Medicine',
    'Preventive Medicine',
    'Telemedicine',
  ];

  @override
  Widget build(BuildContext context) {
    final accentColor = widget.accentColor ?? AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppFonts.labelLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: widget.value,
          onChanged: widget.onChanged,
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: 'Select your specialization',
            hintStyle: AppFonts.bodyMedium.copyWith(color: AppColors.textLight),
            prefixIcon: Icon(
              Icons.medical_services_outlined,
              color: accentColor,
              size: 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: accentColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.error, width: 2),
            ),
            fillColor: Colors.white,
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          style: AppFonts.bodyMedium.copyWith(color: AppColors.textPrimary),
          dropdownColor: Colors.white,
          icon: Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
          items:
              _specializations.map((String specialization) {
                return DropdownMenuItem<String>(
                  value: specialization,
                  child: Text(
                    specialization,
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }
}
