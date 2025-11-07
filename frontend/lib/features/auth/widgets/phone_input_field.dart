import 'package:flutter/material.dart';
import 'package:country_picker/country_picker.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_fonts.dart';

class PhoneInputField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool enabled;
  final Color? accentColor;

  const PhoneInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.accentColor,
  });

  @override
  State<PhoneInputField> createState() => _PhoneInputFieldState();
}

class _PhoneInputFieldState extends State<PhoneInputField> {
  Country _selectedCountry = Country.worldWide;

  @override
  void initState() {
    super.initState();
    // Default to user's locale or a common country
    _selectedCountry = Country.tryParse('US') ?? Country.worldWide;
  }

  void _selectCountry() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      onSelect: (Country country) {
        setState(() {
          _selectedCountry = country;
        });
        // Update the controller with country code if needed
        if (widget.controller.text.isEmpty) {
          widget.controller.text = '+${country.phoneCode}';
          widget.onChanged?.call(widget.controller.text);
        }
      },
      countryListTheme: CountryListThemeData(
        flagSize: 25,
        backgroundColor: Colors.white,
        textStyle: AppFonts.bodyMedium.copyWith(color: AppColors.textPrimary),
        bottomSheetHeight: 500,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        inputDecoration: InputDecoration(
          labelText: 'Search',
          hintText: 'Start typing to search',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: widget.accentColor ?? AppColors.primary,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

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
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          onChanged: widget.onChanged,
          validator: widget.validator,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppFonts.bodyMedium.copyWith(color: AppColors.textLight),
            prefixIcon: GestureDetector(
              onTap: _selectCountry,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_selectedCountry.flagEmoji.isNotEmpty) ...[
                      Text(
                        _selectedCountry.flagEmoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '+${_selectedCountry.phoneCode}',
                        style: AppFonts.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.textSecondary,
                      ),
                    ] else ...[
                      Icon(Icons.phone, color: accentColor, size: 20),
                    ],
                  ],
                ),
              ),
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
            fillColor:
                widget.enabled ? Colors.white : AppColors.backgroundSecondary,
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          style: AppFonts.bodyMedium.copyWith(
            color: widget.enabled ? AppColors.textPrimary : AppColors.textLight,
          ),
        ),
      ],
    );
  }
}
