// frontend/features/auth/auth_common_features/viewmodel/reset_password_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:get/get.dart';
import '../../../../routes/app_routes.dart';
import 'base_auth_viewmodel.dart';

class ResetPasswordViewModel extends BaseAuthViewModel {
  final AuthService _authService = Get.find<AuthService>();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final RxBool obscureNewPassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;

  late final String email;
  late final String otp;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args == null || args['email'] == null || args['otp'] == null) {
      handleError('Invalid reset data');
      Get.offAllNamed(AppRoutes.patientLogin);
      return;
    }
    email = args['email'];
    otp = args['otp'];
  }

  String? validateConfirmPasswordField(String? value) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != newPasswordController.text) return 'Passwords do not match';
    return null;
  }

  @override
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (!_authService.isPasswordStrong(value)) {
      return 'Password must contain at least 8 characters with uppercase, lowercase, digit, and special character';
    }
    return null;
  }

  void toggleNewPasswordVisibility() =>
      obscureNewPassword.value = !obscureNewPassword.value;
  void toggleConfirmPasswordVisibility() =>
      obscureConfirmPassword.value = !obscureConfirmPassword.value;

  Future<void> resetPassword() async {
    if (!formKey.currentState!.validate()) return;
    showLoading();
    try {
      final success = await _authService.resetPassword(
        email,
        otp,
        newPasswordController.text,
      );
      if (success) {
        handleSuccess('Password reset successfully!');
        Get.offAllNamed(AppRoutes.patientLogin);
      } else {
        handleError('Failed to reset password');
      }
    } catch (e) {
      handleError('Error: ${e.toString()}');
    } finally {
      hideLoading();
    }
  }

  @override
  void onClose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
