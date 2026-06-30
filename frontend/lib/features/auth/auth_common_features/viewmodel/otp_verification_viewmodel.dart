// frontend/features/auth/auth_common_features/viewmodel/otp_verification_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:get/get.dart';
import '../../../../routes/app_routes.dart';

class OtpVerificationViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final TextEditingController otpController = TextEditingController();

  final RxBool isLoading = false.obs;
  late final String email;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args == null || args['email'] == null) {
      Get.snackbar('Error', 'Missing OTP verification arguments');
      Get.offAllNamed(AppRoutes.patientLogin);
      return;
    }
    email = args['email'];
  }

  String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'OTP is required';
    }
    if (value.length != 6) {
      return 'OTP must be 6 digits';
    }
    return null;
  }

  Future<void> verifyOtp() async {
    final otp = otpController.text.trim();
    if (validateOtp(otp) != null) {
      Get.snackbar('Invalid OTP', validateOtp(otp)!);
      return;
    }

    isLoading.value = true;
    try {
      final success = await _authService.verifyOTP(email, otp);
      if (success) {
        Get.snackbar('Success', 'OTP Verified Successfully!');
        Get.offNamed(
          AppRoutes.resetPassword,
          arguments: {'email': email, 'otp': otp},
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Verification failed. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    isLoading.value = true;
    try {
      await _authService.sendOTP(email);
      Get.snackbar('OTP Resent', 'A new OTP has been sent to $email');
    } catch (e) {
      Get.snackbar('Error', 'Failed to resend OTP. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    otpController.dispose();
    super.onClose();
  }
}
