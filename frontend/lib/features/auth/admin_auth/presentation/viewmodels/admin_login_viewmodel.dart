// frontend/features/auth/admin_auth/presentation/viewmodel/admin_login_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';

class AdminLoginViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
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

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value.length < 8) {
      return AppStrings.passwordTooShort;
    }
    return null;
  }

  // Future<void> login() async {
  //   if (!formKey.currentState!.validate()) {
  //     return;
  //   }
  //   try {
  //     isLoading.value = true;
  //     final success = await _authService.login(
  //       emailController.text.trim(),
  //       passwordController.text,
  //     );
  //     if (success) {
  //       // Navigate to the splash screen to handle the user's home redirection
  //       Get.offAllNamed(AppRoutes.splash);
  //     } else {
  //       Get.snackbar(
  //         AppStrings.error,
  //         AppStrings.loginFailed,
  //         snackPosition: SnackPosition.BOTTOM,
  //       );
  //     }
  //   } catch (e) {
  //     Get.snackbar(
  //       AppStrings.error,
  //       AppStrings.loginFailed,
  //       snackPosition: SnackPosition.BOTTOM,
  //     );
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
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
        if (_authService.isAdmin) {
          await Future.delayed(const Duration(milliseconds: 100));
          Get.offAllNamed(AppRoutes.adminDashboard);
        } else {
          Get.snackbar(
            AppStrings.error,
            'This account is not registered as an administrator',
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

  void goToForgotPassword() {
    Get.toNamed(AppRoutes.forgotPassword);
  }
}
