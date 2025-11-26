import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/core/services/google_auth_service.dart';
import 'package:frontend/core/services/phone_validation_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';

class PatientRegisterViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final GoogleAuthService _googleAuthService = Get.find<GoogleAuthService>();
  // final networkService = Get.find<NetworkService>();

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController emergencyContactController =
      TextEditingController();
  final TextEditingController medicalHistoryController =
      TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Observable properties
  final RxBool isLoading = false.obs;
  final RxBool isGoogleSignInLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  final RxBool agreedToTerms = false.obs;

  final RxString selectedGender = ''.obs;
  final RxString selectedBloodType = ''.obs;
  final RxString passwordStrength = ''.obs;

  @override
  void onClose() {
    // Delayed disposal to ensure all widget rebuilds complete before disposing
    Future.delayed(const Duration(milliseconds: 100), () {
      fullNameController.dispose();
      emailController.dispose();
      phoneController.dispose();
      ageController.dispose();
      emergencyContactController.dispose();
      medicalHistoryController.dispose();
      passwordController.dispose();
      confirmPasswordController.dispose();
    });
    super.onClose();
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Toggle confirm password visibility
  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  /// Check password strength
  void checkPasswordStrength(String password) {
    if (password.isEmpty) {
      passwordStrength.value = '';
      return;
    }

    passwordStrength.value = _authService.getPasswordStrengthText(password);
  }

  /// Get password strength color
  Color getPasswordStrengthColor() {
    switch (passwordStrength.value) {
      case 'Weak password':
        return AppColors.error;
      case 'Fair password':
        return AppColors.warning;
      case 'Good password':
        return AppColors.info;
      case 'Strong password':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  /// Validate full name
  String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    if (value.trim().split(' ').length < 2) {
      return 'Please enter your full name';
    }

    return null;
  }

  /// Validate email
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) {
      return AppStrings.invalidEmail;
    }

    return null;
  }

  /// Validate phone
  String? validatePhone(String? value) {
    return PhoneValidationService.validatePhoneInput(value);
  }

  /// Validate age
  String? validateAge(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    final age = int.tryParse(value);
    if (age == null || age < 1 || age > 150) {
      return AppStrings.invalidAge;
    }

    return null;
  }

  /// Validate gender
  String? validateGender(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    return null;
  }

  /// Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    if (!_authService.isPasswordStrong(value)) {
      return 'Password must contain at least 8 characters with uppercase, lowercase, digit, and special character';
    }

    return null;
  }

  /// Validate confirm password
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    if (value != passwordController.text) {
      return AppStrings.passwordsDoNotMatch;
    }

    return null;
  }

  /// Register patient
  Future<void> register() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (!agreedToTerms.value) {
      Get.snackbar(
        AppStrings.error,
        'Please agree to the terms and conditions',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;

      final userData = {
        'user_type': 'patient',
        'full_name': fullNameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'password': passwordController.text,
        'age': int.parse(ageController.text),
        'gender': selectedGender.value,
        'blood_type':
            selectedBloodType.value.isEmpty ? null : selectedBloodType.value,
        'emergency_contact':
            emergencyContactController.text.trim().isEmpty
                ? null
                : emergencyContactController.text.trim(),
        'medical_history':
            medicalHistoryController.text.trim().isEmpty
                ? null
                : medicalHistoryController.text.trim(),
      };

      final success = await _authService.register(userData);

      if (success) {
        await Future.delayed(const Duration(milliseconds: 100));
        // Use Get.offNamed instead of Get.offAllNamed to avoid disposing all controllers
        Get.offNamed(AppRoutes.patientLogin);
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.registrationFailed,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign up with Google
  Future<void> signUpWithGoogle() async {
    try {
      isGoogleSignInLoading.value = true;

      // Use the comprehensive Google Auth service for registration
      final success = await _googleAuthService.signUpWithGoogle(
        userType: 'patient',
        additionalData: {
          // Add any additional patient-specific data if needed
        },
      );

      if (success) {
        // Navigate to appropriate home screen based on auth service
        final homeRoute = _authService.getHomeRoute();
        Get.offAllNamed(homeRoute);
      }
      // Error handling is done within the GoogleAuthService
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Google registration failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isGoogleSignInLoading.value = false;
    }
  }
}
