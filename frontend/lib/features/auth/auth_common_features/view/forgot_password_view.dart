import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../core/shared_widgets/custom_appbar.dart';
import '../../../../core/shared_widgets/loading_overlay.dart';
import '../viewmodel/forgot_password_viewmodel.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/auth_button.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.put(ForgotPasswordViewModel());
    final userType = Get.parameters['userType'] ?? 'patient';
    final accentColor =
        userType == 'doctor' ? AppColors.doctor : AppColors.patient;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar:
          userType == 'doctor'
              ? CustomAppBar.doctor(
                title: 'Forgot Password',
                backgroundColor: AppColors.doctor,
              )
              : CustomAppBar.patient(
                title: 'Forgot Password',
                backgroundColor: AppColors.patient,
              ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: viewModel.isLoading.value,
          message: 'Sending verification code...',
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: GlobalKey<FormState>(),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),

                    // Icon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_reset,
                        size: 50,
                        color: accentColor,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Title
                    Text(
                      'Forgot your password?',
                      style: AppFonts.headlineMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      'No worries! Enter your email address and we\'ll send you a verification code to reset your password.',
                      style: AppFonts.bodyLarge.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 40),

                    // Email Field
                    CustomTextField(
                      controller: viewModel.emailController,
                      label: 'Email Address',
                      hint: 'Enter your registered email',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      validator: viewModel.validateEmail,
                    ),

                    const SizedBox(height: 32),

                    // Send OTP Button
                    AuthButton(
                      text: 'Send Verification Code',
                      onPressed:
                          () =>
                              viewModel.sendOTP(viewModel.emailController.text),
                      backgroundColor: accentColor,
                    ),
                    const SizedBox(height: 24),

                    // Back to Login
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'Back to Login',
                        style: AppFonts.bodyMedium.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Help Text
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: accentColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Need Help?',
                                style: AppFonts.labelLarge.copyWith(
                                  color: accentColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Make sure to check your spam folder. The verification code will expire in 10 minutes. If you don\'t receive the code, you can request a new one.',
                            style: AppFonts.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
