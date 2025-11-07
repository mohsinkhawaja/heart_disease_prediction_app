// frontend/features/auth/auth_common_features/viewmodel/forgot_password_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';

class ForgotPasswordViewModel extends GetxController {
  final TextEditingController emailController = TextEditingController();
  final AuthService _authService = Get.find<AuthService>();
  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w.+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  Future<void> sendOTP(String userType) async {
    final email = emailController.text.trim();
    if (validateEmail(email) != null) {
      Get.snackbar('Error', 'Please enter a valid email address');
      return;
    }
    isLoading.value = true;
    try {
      final success = await _authService.sendOTP(email);
      if (success) {
        Get.snackbar('Success', 'OTP sent to your email!');
        Get.toNamed(AppRoutes.otpVerification, arguments: {'email': email});
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to send OTP. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }
}
