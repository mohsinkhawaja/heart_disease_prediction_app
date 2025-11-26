import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/auth_service.dart';
// import 'package:frontend/core/services/google_auth_service.dart';
import 'package:frontend/core/services/phone_validation_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';

class DoctorRegisterViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final ApiService _apiService = Get.find<ApiService>();
  // final GoogleAuthService _googleAuthService = Get.find<GoogleAuthService>();

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Controllers
  // NOTE: Do not dispose these manually in onClose to avoid GetX/Flutter lifecycle collisions
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController specializationController =
      TextEditingController();
  final TextEditingController licenseNumberController = TextEditingController();
  final TextEditingController yearsExperienceController =
      TextEditingController();
  final TextEditingController educationController = TextEditingController();
  final TextEditingController consultationFeeController =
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
  final RxBool agreedToProfessionalTerms = false.obs;

  // Specialization selection
  final RxString selectedSpecialization = ''.obs;

  final RxString passwordStrength = ''.obs;
  final RxString loadingMessage = 'Please wait...'.obs;

  // File selection - Using XFile for cross-platform compatibility
  final Rx<XFile?> selectedCredentialsFile = Rx<XFile?>(null);

  @override
  void onClose() {
    // Do NOT dispose controllers here.
    // GetX and Dart GC will handle memory when the View is destroyed.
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

  /// Select credentials file (triggered by FilePicker)
  Future<void> pickFile() async {
    try {
      // Unfocus keyboard before opening system picker
      FocusManager.instance.primaryFocus?.unfocus();

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final platformFile = result.files.first;

        // Check file size (max 10MB)
        if (platformFile.size > 10 * 1024 * 1024) {
          Get.snackbar(
            AppStrings.error,
            'File size must be less than 10MB',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }

        // Create XFile from PlatformFile
        if (platformFile.path != null) {
          // For mobile/desktop, use path
          selectedCredentialsFile.value = XFile(platformFile.path!);
        } else if (platformFile.bytes != null) {
          // For web, use bytes
          selectedCredentialsFile.value = XFile.fromData(
            platformFile.bytes!,
            name: platformFile.name,
            mimeType: platformFile.extension,
          );
        } else {
          Get.snackbar(
            AppStrings.error,
            'Could not read file data.',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Error selecting file: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Helper method if the Widget passes the file directly
  void setFile(XFile? file) {
    selectedCredentialsFile.value = file;
  }

  /// Validation methods
  String? validateFullName(String? value) {
    if (value == null || value.isEmpty) return AppStrings.fieldRequired;
    if (value.trim().split(' ').length < 2)
      return 'Please enter your full name';
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return AppStrings.fieldRequired;
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) return AppStrings.invalidEmail;
    return null;
  }

  String? validatePhone(String? value) {
    return PhoneValidationService.validatePhoneInput(value);
  }

  String? validateSpecialization(String? value) {
    return value == null || value.isEmpty ? AppStrings.fieldRequired : null;
  }

  String? validateLicenseNumber(String? value) {
    return value == null || value.isEmpty ? AppStrings.fieldRequired : null;
  }

  String? validateYearsExperience(String? value) {
    if (value == null || value.isEmpty) return AppStrings.fieldRequired;
    final years = int.tryParse(value);
    if (years == null || years < 0 || years > 70)
      return 'Please enter valid years';
    return null;
  }

  String? validateEducation(String? value) {
    return value == null || value.isEmpty ? AppStrings.fieldRequired : null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return AppStrings.fieldRequired;
    if (!_authService.isPasswordStrong(value)) {
      return 'Password must contain at least 8 characters with uppercase, lowercase, digit, and special character';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return AppStrings.fieldRequired;
    if (value != passwordController.text) return AppStrings.passwordsDoNotMatch;
    return null;
  }

  /// Register doctor
  Future<void> register() async {
    // 1. CRITICAL: Unfocus keyboard to prevent "Disposed Controller" crashes
    FocusManager.instance.primaryFocus?.unfocus();

    // Small delay to let keyboard animation finish
    await Future.delayed(const Duration(milliseconds: 100));

    if (!formKey.currentState!.validate()) {
      return;
    }

    if (!agreedToTerms.value || !agreedToProfessionalTerms.value) {
      Get.snackbar(
        AppStrings.error,
        'Please agree to all terms and conditions',
      );
      return;
    }

    if (selectedCredentialsFile.value == null) {
      Get.snackbar(
        AppStrings.error,
        'Please upload your professional credentials',
      );
      return;
    }

    try {
      isLoading.value = true;
      loadingMessage.value = 'Creating your doctor account...';

      final userData = {
        'user_type': 'doctor',
        'full_name': fullNameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'password': passwordController.text,
        'specialization': selectedSpecialization.value,
        'license_number': licenseNumberController.text.trim(),
        'years_experience': int.parse(yearsExperienceController.text),
        'education': educationController.text.trim(),
        'consultation_fee':
            consultationFeeController.text.isEmpty
                ? null
                : double.tryParse(consultationFeeController.text),
      };

      final success = await _authService.register(userData);

      if (success) {
        loadingMessage.value = 'Uploading credentials...';

        try {
          // Upload using the apiService which expects File (not XFile) based on your existing integration
          await _apiService.uploadFile(
            '/api/auth/register/doctor/upload-credentials',
            selectedCredentialsFile.value!,
            fields: {'email': emailController.text.trim()},
          );

          Get.snackbar(
            AppStrings.success,
            'Application submitted successfully! You will be notified once approved.',
            duration: const Duration(seconds: 5),
          );

          // Safe Navigation
          Get.offNamed(AppRoutes.doctorLogin);
        } catch (e) {
          Get.snackbar(
            AppStrings.warning,
            'Account created but credential upload failed. Please contact support.',
            duration: const Duration(seconds: 5),
          );
          Get.offNamed(AppRoutes.doctorLogin);
        }
      }
    } catch (e) {
      Get.snackbar(AppStrings.error, AppStrings.registrationFailed);
    } finally {
      isLoading.value = false;
      loadingMessage.value = 'Please wait...';
    }
  }

  // ... [Google Sign In Code remains same as previously provided] ...
}
