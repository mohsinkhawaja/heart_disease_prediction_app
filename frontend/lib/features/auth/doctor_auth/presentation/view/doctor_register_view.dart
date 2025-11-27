import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_fonts.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/doctor_auth/presentation/viewmodels/doctor_register_viewmodel.dart';
import 'package:frontend/features/auth/widgets/auth_button.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:frontend/features/auth/widgets/file_upload_field.dart';
import 'package:frontend/features/auth/widgets/phone_input_field.dart';
import 'package:frontend/features/auth/widgets/specialization_dropdown.dart';
import 'package:frontend/features/auth/widgets/google_signin_button.dart';
import 'package:get/get.dart';

class DoctorRegisterView extends GetView<DoctorRegisterViewModel> {
  const DoctorRegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(title: 'Doctor Registration'),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          message: controller.loadingMessage.value,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),

                  // Header
                  Text(
                    'Apply as Doctor',
                    style: AppFonts.headlineMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Join our platform to review ECG reports and help patients',
                    style: AppFonts.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 32),

                  // Google Sign Up Option
                  Obx(
                    () => GoogleSignInButton(
                      onPressed: controller.signUpWithGoogle,
                      isLoading: controller.isGoogleSignInLoading.value,
                      accentColor: AppColors.doctor,
                      text: 'Sign up with Google',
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

                  const SizedBox(height: 32), // Personal Information Section
                  _SectionHeader(title: 'Personal Information'),

                  const SizedBox(height: 16),

                  // Full Name
                  CustomTextField(
                    controller: controller.fullNameController,
                    label: AppStrings.fullName,
                    hint: 'Dr. John Smith',
                    prefixIcon: Icons.person_outlined,
                    validator: controller.validateFullName,
                  ),

                  const SizedBox(height: 16),

                  // Email
                  CustomTextField(
                    controller: controller.emailController,
                    label: AppStrings.email,
                    hint: 'professional@hospital.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                    validator: controller.validateEmail,
                  ),

                  const SizedBox(height: 16),

                  // Phone
                  PhoneInputField(
                    controller: controller.phoneController,
                    label: AppStrings.phoneNumber,
                    hint: 'Professional contact number',
                    validator: controller.validatePhone,
                    accentColor: AppColors.doctor,
                  ),
                  const SizedBox(height: 24),

                  // Professional Information Section
                  _SectionHeader(title: 'Professional Information'),

                  const SizedBox(height: 16),

                  // Specialization
                  SpecializationDropdown(
                    label: AppStrings.specialization,
                    value:
                        controller.selectedSpecialization.value.isEmpty
                            ? null
                            : controller.selectedSpecialization.value,
                    onChanged: (value) {
                      if (value != null) {
                        controller.selectedSpecialization.value = value;
                      }
                    },
                    validator: controller.validateSpecialization,
                    accentColor: AppColors.doctor,
                  ),
                  const SizedBox(height: 16),

                  // License Number
                  CustomTextField(
                    controller: controller.licenseNumberController,
                    label: AppStrings.licenseNumber,
                    hint: 'Medical license number',
                    prefixIcon: Icons.badge_outlined,
                    validator: controller.validateLicenseNumber,
                  ),

                  const SizedBox(height: 16),

                  // Years of Experience
                  CustomTextField(
                    controller: controller.yearsExperienceController,
                    label: AppStrings.yearsExperience,
                    hint: 'Years of practice',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.work_outline,
                    validator: controller.validateYearsExperience,
                  ),

                  const SizedBox(height: 16),

                  // Education
                  CustomTextField(
                    controller: controller.educationController,
                    label: AppStrings.education,
                    hint: 'Medical degree, university, residency details',
                    prefixIcon: Icons.school_outlined,
                    maxLines: 3,
                    validator: controller.validateEducation,
                  ),

                  const SizedBox(height: 16),

                  // Consultation Fee (Optional)
                  CustomTextField(
                    controller: controller.consultationFeeController,
                    label: AppStrings.consultationFee,
                    hint: 'Consultation fee (optional)',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.attach_money_outlined,
                  ),

                  const SizedBox(height: 24),

                  // Credentials Upload Section
                  _SectionHeader(title: 'Professional Credentials'),

                  const SizedBox(height: 8),

                  Text(
                    'Please upload your medical credentials for verification',
                    style: AppFonts.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // File Upload Field
                  FileUploadField(
                    label: 'Medical Credentials',
                    onFileSelected:
                        (file) =>
                            controller.selectedCredentialsFile.value = file,
                    selectedFile: controller.selectedCredentialsFile,
                    acceptedTypes: const ['.pdf', '.jpg', '.jpeg', '.png'],
                    maxSizeInMB: 10,
                  ),
                  const SizedBox(height: 24),

                  // Security Section
                  _SectionHeader(title: 'Security'),

                  const SizedBox(height: 16),

                  // Password
                  Obx(
                    () => CustomTextField(
                      controller: controller.passwordController,
                      label: AppStrings.password,
                      hint: 'Create a strong password',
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
                      onChanged: controller.checkPasswordStrength,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Password Strength Indicator
                  Obx(
                    () =>
                        controller.passwordStrength.value.isNotEmpty
                            ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: controller
                                    .getPasswordStrengthColor()
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                controller.passwordStrength.value,
                                style: AppFonts.bodySmall.copyWith(
                                  color: controller.getPasswordStrengthColor(),
                                ),
                              ),
                            )
                            : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 16),

                  // Confirm Password
                  Obx(
                    () => CustomTextField(
                      controller: controller.confirmPasswordController,
                      label: AppStrings.confirmPassword,
                      hint: 'Confirm your password',
                      obscureText: controller.obscureConfirmPassword.value,
                      prefixIcon: Icons.lock_outlined,
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.obscureConfirmPassword.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: controller.toggleConfirmPasswordVisibility,
                      ),
                      validator: controller.validateConfirmPassword,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Professional Agreement
                  Obx(
                    () => CheckboxListTile(
                      value: controller.agreedToProfessionalTerms.value,
                      onChanged:
                          (value) =>
                              controller.agreedToProfessionalTerms.value =
                                  value ?? false,
                      title: RichText(
                        text: TextSpan(
                          style: AppFonts.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  'I certify that I am a licensed medical professional and agree to the ',
                            ),
                            TextSpan(
                              text: 'Professional Code of Conduct',
                              style: TextStyle(
                                color: AppColors.doctor,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Terms and Conditions
                  Obx(
                    () => CheckboxListTile(
                      value: controller.agreedToTerms.value,
                      onChanged:
                          (value) =>
                              controller.agreedToTerms.value = value ?? false,
                      title: RichText(
                        text: TextSpan(
                          style: AppFonts.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          children: [
                            const TextSpan(text: 'I agree to the '),
                            TextSpan(
                              text: 'Terms of Service',
                              style: TextStyle(
                                color: AppColors.doctor,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: AppColors.doctor,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Register Button
                  AuthButton(
                    text: 'Submit Application',
                    onPressed: controller.register,
                    backgroundColor: AppColors.doctor,
                  ),

                  const SizedBox(height: 24),

                  // Login Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: AppFonts.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Get.back(),
                        child: Text(
                          AppStrings.login,
                          style: AppFonts.bodyMedium.copyWith(
                            color: AppColors.doctor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Application Notice
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              color: AppColors.warning,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Application Review Process',
                              style: AppFonts.labelLarge.copyWith(
                                color: AppColors.warning,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your application will be reviewed by our medical board. This process typically takes 2-3 business days. You will be notified via email once your account is approved.',
                          style: AppFonts.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppFonts.titleMedium.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
