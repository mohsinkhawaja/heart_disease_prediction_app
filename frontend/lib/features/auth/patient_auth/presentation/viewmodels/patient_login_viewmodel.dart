import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/core/services/google_auth_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';

class PatientLoginViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final GoogleAuthService _googleAuthService = Get.find<GoogleAuthService>();

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Observable properties
  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool isGoogleSignInLoading = false.obs;

  @override
  void onClose() {
    // Delayed disposal to ensure all widget rebuilds complete before disposing
    Future.delayed(const Duration(milliseconds: 100), () {
      emailController.dispose();
      passwordController.dispose();
    });
    super.onClose();
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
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

  /// Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value.length < 8) {
      return AppStrings.passwordTooShort;
    }
    return null;
  }

  /// Login user
  Future<void> login() async {
    // 1. Unfocus keyboard immediately to prevent 'disposed' errors
    FocusManager.instance.primaryFocus?.unfocus();

    if (!formKey.currentState!.validate()) {
      return;
    }

    try {
      isLoading.value = true;

      final success = await _authService.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (success) {
        if (_authService.isPatient) {
          // Success: Clear stack and go home
          Get.offAllNamed(AppRoutes.patientHome);
        } else {
          Get.snackbar(
            AppStrings.error,
            'This account is not registered as a patient',
            snackPosition: SnackPosition.BOTTOM,
          );
          await _authService.logout();
        }
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        AppStrings.loginFailed,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Navigate to registration
  void goToRegister() {
    // Unfocus keyboard first
    FocusManager.instance.primaryFocus?.unfocus();
    // Use .toNamed so Login page stays active (no dispose error)
    Get.toNamed(AppRoutes.patientRegister);
  }

  /// Navigate to forgot password
  void goToForgotPassword() {
    FocusManager.instance.primaryFocus?.unfocus();
    Get.toNamed(AppRoutes.forgotPassword);
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    // Unfocus first
    FocusManager.instance.primaryFocus?.unfocus();

    try {
      isGoogleSignInLoading.value = true;
      final success = await _googleAuthService.signInWithGoogle();

      if (success) {
        final homeRoute = _authService.getHomeRoute();
        Get.offAllNamed(homeRoute);
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Google sign in failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isGoogleSignInLoading.value = false;
    }
  }
}
