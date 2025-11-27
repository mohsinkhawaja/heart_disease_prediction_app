import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/core/services/google_auth_service.dart';
import 'package:frontend/core/services/phone_validation_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:frontend/features/auth/doctor_auth/presentation/viewmodels/doctor_login_viewmodel.dart';

class DoctorRegisterViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final ApiService _apiService = Get.find<ApiService>();
  final GoogleAuthService _googleAuthService = Get.find<GoogleAuthService>();

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Controllers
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
  final RxString selectedSpecialization = ''.obs;

  final RxString passwordStrength = ''.obs;
  final RxString loadingMessage = 'Please wait...'.obs;

  // File selection - Using XFile for cross-platform compatibility
  final Rx<XFile?> selectedCredentialsFile = Rx<XFile?>(null);

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    specializationController.dispose();
    licenseNumberController.dispose();
    yearsExperienceController.dispose();
    educationController.dispose();
    consultationFeeController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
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

  /// Select credentials file
  Future<void> selectCredentialsFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
        withData: kIsWeb, // Required for web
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

  /// Validation methods
  String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    if (value.trim().split(' ').length < 2) {
      return 'Please enter your full name';
    }

    return null;
  }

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

  String? validatePhone(String? value) {
    return PhoneValidationService.validatePhoneInput(value);
  }

  String? validateSpecialization(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    return null;
  }

  String? validateLicenseNumber(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    return null;
  }

  String? validateYearsExperience(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    final years = int.tryParse(value);
    if (years == null || years < 0 || years > 70) {
      return 'Please enter valid years of experience';
    }

    return null;
  }

  String? validateEducation(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    if (!_authService.isPasswordStrong(value)) {
      return 'Password must contain at least 8 characters with uppercase, lowercase, digit, and special character';
    }

    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    if (value != passwordController.text) {
      return AppStrings.passwordsDoNotMatch;
    }

    return null;
  }

  /// Register doctor
  Future<void> register() async {
    print('🔍 DEBUG: Register button clicked');

    if (!formKey.currentState!.validate()) {
      print('❌ DEBUG: Form validation failed');
      Get.snackbar(
        AppStrings.error,
        'Please fill all required fields correctly',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    print('✅ DEBUG: Form validation passed');

    if (!agreedToTerms.value || !agreedToProfessionalTerms.value) {
      print(
        '❌ DEBUG: Terms not agreed - agreedToTerms: ${agreedToTerms.value}, agreedToProfessionalTerms: ${agreedToProfessionalTerms.value}',
      );
      Get.snackbar(
        AppStrings.error,
        'Please agree to all terms and conditions',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    print('✅ DEBUG: Terms agreed');

    if (selectedCredentialsFile.value == null) {
      print('❌ DEBUG: No credentials file selected');
      Get.snackbar(
        AppStrings.error,
        'Please upload your professional credentials',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    print(
      '✅ DEBUG: Credentials file selected: ${selectedCredentialsFile.value?.name}',
    );

    try {
      isLoading.value = true;
      loadingMessage.value = 'Creating your doctor account...';

      // First, register the doctor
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
        // Then upload credentials
        loadingMessage.value = 'Uploading credentials...';

        try {
          await _apiService.uploadFile(
            '/api/auth/register/doctor/upload-credentials',
            selectedCredentialsFile.value!,
            fields: {'email': emailController.text.trim()},
          );

          Get.snackbar(
            AppStrings.success,
            'Application submitted successfully! You will be notified once approved.',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 5),
          );
          await Future.delayed(const Duration(milliseconds: 100));
          // Force delete any existing login controller to prevent disposed controller errors
          Get.delete<DoctorLoginViewModel>(force: true);
          Get.offAllNamed(AppRoutes.doctorLogin);
        } catch (e) {
          Get.snackbar(
            AppStrings.warning,
            'Account created but credential upload failed. Please contact support.',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 5),
          );

          // Force delete any existing login controller to prevent disposed controller errors
          Get.delete<DoctorLoginViewModel>(force: true);
          Get.offAllNamed(AppRoutes.doctorLogin);
        }
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.registrationFailed,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
      loadingMessage.value = 'Please wait...';
    }
  }

  /// Sign up with Google
  Future<void> signUpWithGoogle() async {
    try {
      isGoogleSignInLoading.value = true;

      // Use the comprehensive Google Auth service for registration
      final success = await _googleAuthService.signUpWithGoogle(
        userType: 'doctor',
        additionalData: {
          // Add any additional doctor-specific data if needed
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
