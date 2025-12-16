import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_fonts.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/patient_auth/presentation/viewmodels/patient_register_viewmodel.dart';
import 'package:frontend/features/auth/widgets/auth_button.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:frontend/features/auth/widgets/phone_input_field.dart';
import 'package:frontend/features/auth/widgets/google_signin_button.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';

class PatientRegisterView extends GetView<PatientRegisterViewModel> {
  const PatientRegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.patient(
        title: 'Patient Registration',
        backgroundColor: AppColors.patient,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          message: 'Creating your account...',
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
                    'Create Patient Account',
                    style: AppFonts.headlineMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Join our platform to get AI-powered ECG analysis',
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
                      accentColor: AppColors.patient,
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

                  const SizedBox(height: 32),

                  // Personal Information Section
                  _SectionHeader(title: 'Personal Information'),

                  const SizedBox(height: 16),

                  // Full Name
                  CustomTextField(
                    controller: controller.fullNameController,
                    label: AppStrings.fullName,
                    hint: 'Enter your full name',
                    prefixIcon: Icons.person_outlined,
                    validator: controller.validateFullName,
                  ),

                  const SizedBox(height: 16),

                  // Email
                  CustomTextField(
                    controller: controller.emailController,
                    label: AppStrings.email,
                    hint: 'Enter your email',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                    validator: controller.validateEmail,
                  ),

                  const SizedBox(height: 16),

                  // Phone
                  PhoneInputField(
                    controller: controller.phoneController,
                    label: AppStrings.phoneNumber,
                    hint: 'Enter your phone number',
                    validator: controller.validatePhone,
                    accentColor: AppColors.patient,
                  ),

                  const SizedBox(height: 16),

                  // Age and Gender Row
                  Row(
                    children: [
                      // Age
                      Expanded(
                        child: CustomTextField(
                          controller: controller.ageController,
                          label: AppStrings.age,
                          hint: 'Age',
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.cake_outlined,
                          validator: controller.validateAge,
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Gender
                      Expanded(
                        child: Obx(
                          () => DropdownButtonFormField<String>(
                            initialValue:
                                controller.selectedGender.value.isEmpty
                                    ? null
                                    : controller.selectedGender.value,
                            decoration: const InputDecoration(
                              labelText: AppStrings.gender,
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder(),
                            ),
                            items:
                                ['Male', 'Female', 'Other']
                                    .map(
                                      (gender) => DropdownMenuItem(
                                        value: gender.toLowerCase(),
                                        child: Text(gender),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                controller.selectedGender.value = value;
                              }
                            },
                            validator: controller.validateGender,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Medical Information Section
                  _SectionHeader(title: 'Medical Information (Optional)'),

                  const SizedBox(height: 16),

                  // Blood Type
                  Obx(
                    () => DropdownButtonFormField<String>(
                      initialValue:
                          controller.selectedBloodType.value.isEmpty
                              ? null
                              : controller.selectedBloodType.value,
                      decoration: const InputDecoration(
                        labelText: AppStrings.bloodType,
                        prefixIcon: Icon(Icons.bloodtype_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items:
                          ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.selectedBloodType.value = value;
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Emergency Contact
                  CustomTextField(
                    controller: controller.emergencyContactController,
                    label: AppStrings.emergencyContact,
                    hint: 'Emergency contact person and phone',
                    prefixIcon: Icons.contact_emergency_outlined,
                    maxLines: 2,
                  ),

                  const SizedBox(height: 16),

                  // Medical History
                  CustomTextField(
                    controller: controller.medicalHistoryController,
                    label: AppStrings.medicalHistory,
                    hint:
                        'Any relevant medical history, conditions, or medications',
                    prefixIcon: Icons.medical_information_outlined,
                    maxLines: 3,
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
                                color: AppColors.patient,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: AppColors.patient,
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
                    text: 'Create Account',
                    onPressed: controller.register,
                    backgroundColor: AppColors.patient,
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
                        onPressed: () => Get.offNamed(AppRoutes.patientLogin),
                        child: Text(
                          AppStrings.login,
                          style: AppFonts.bodyMedium.copyWith(
                            color: AppColors.patient,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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
