import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/core/services/google_auth_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';

class DoctorLoginViewModel extends GetxController {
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
    emailController.dispose();
    passwordController.dispose();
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

  /// Login doctor
  Future<void> login() async {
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
        // Check if user is actually a doctor
        if (_authService.isDoctor) {
          if (_authService.isDoctorApproved) {
            Get.offAllNamed(AppRoutes.doctorDashboard);
          } else {
            Get.defaultDialog(
              title: "Account Pending",
              middleText:
                  "Your account is currently pending approval by an admin. You will be able to login once approved.",
              textConfirm: "OK",
              confirmTextColor: Colors.white,
              onConfirm: () async {
                Get.back(); // Close dialog
                await _authService.logout();
              },
            );
          }
        } else {
          Get.snackbar(
            AppStrings.error,
            'This account is not registered as a doctor',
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
    Get.toNamed(AppRoutes.doctorRegister);
  }

  /// Navigate to forgot password
  void goToForgotPassword() {
    Get.toNamed(AppRoutes.forgotPassword);
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      isGoogleSignInLoading.value = true;

      // Use the comprehensive Google Auth service
      final success = await _googleAuthService.signInWithGoogle();

      if (success) {
        // Navigate to appropriate home screen based on auth service
        final homeRoute = _authService.getHomeRoute();
        Get.offAllNamed(homeRoute);
      }
      // Error handling is done within the GoogleAuthService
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
