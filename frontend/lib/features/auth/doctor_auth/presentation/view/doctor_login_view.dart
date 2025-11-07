import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_fonts.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/doctor_auth/presentation/viewmodels/doctor_login_viewmodel.dart';
import 'package:frontend/features/auth/widgets/auth_button.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:frontend/features/auth/widgets/google_signin_button.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';

class DoctorLoginView extends GetView<DoctorLoginViewModel> {
  const DoctorLoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(title: 'Doctor Login'),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          message: AppStrings.pleaseWait,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),

                  // Welcome Text
                  Text(
                    'Welcome Doctor',
                    style: AppFonts.headlineMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Sign in to review ECG reports and help patients',
                    style: AppFonts.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // Medical Icon
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.doctor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.medical_services,
                        size: 40,
                        color: AppColors.doctor,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Email Field
                  CustomTextField(
                    controller: controller.emailController,
                    label: AppStrings.email,
                    hint: 'Enter your professional email',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                    validator: controller.validateEmail,
                  ),

                  const SizedBox(height: 20),

                  // Password Field
                  Obx(
                    () => CustomTextField(
                      controller: controller.passwordController,
                      label: AppStrings.password,
                      hint: 'Enter your password',
                      obscureText: controller.obscurePassword.value,
                      prefixIcon: Icons.lock_outlined,
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.obscurePassword.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: controller.togglePasswordVisibility,
                      ),
                      validator: controller.validatePassword,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Forgot Password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        controller.goToForgotPassword();
                      },
                      child: Text(
                        AppStrings.forgotPassword,
                        style: AppFonts.bodyMedium.copyWith(
                          color: AppColors.doctor,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Login Button
                  AuthButton(
                    text: AppStrings.login,
                    onPressed: controller.login,
                    backgroundColor: AppColors.doctor,
                  ),

                  const SizedBox(height: 24),

                  // Divider
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text('OR'),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Google Sign In Button
                  Obx(
                    () => GoogleSignInButton(
                      onPressed: controller.signInWithGoogle,
                      isLoading: controller.isGoogleSignInLoading.value,
                      accentColor: AppColors.doctor,
                      text: 'Continue with Google',
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Divider
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text('OR'),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Register Button
                  OutlinedButton(
                    onPressed: () => Get.toNamed(AppRoutes.doctorRegister),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.doctor),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Apply as Doctor',
                      style: AppFonts.bodyLarge.copyWith(
                        color: AppColors.doctor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Doctor Notice
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.doctor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.doctor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: AppColors.doctor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Doctor Account Notice',
                              style: AppFonts.labelLarge.copyWith(
                                color: AppColors.doctor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Doctor accounts require verification of medical credentials. After registration, your account will be reviewed by our admin team before activation.',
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
    );
  }
}
