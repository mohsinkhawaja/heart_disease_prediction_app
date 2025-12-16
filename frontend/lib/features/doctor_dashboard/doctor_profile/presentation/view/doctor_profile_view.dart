import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/patient_dashboard/patient_profile/widgets/profile_field.dart';
import 'package:frontend/features/patient_dashboard/patient_profile/widgets/profile_header.dart';
import 'package:get/get.dart';
import '../viewmodel/doctor_profile_viewmodel.dart';

class DoctorProfileView extends GetView<DoctorProfileViewModel> {
  const DoctorProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(
        title: AppStrings.profile,
        actions: [
          Obx(
            () => TextButton(
              onPressed:
                  controller.isEditing.value
                      ? controller.saveProfile
                      : controller.enableEditing,
              child: Text(
                controller.isEditing.value ? 'Save' : 'Edit',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ProfileHeader(
                  user: controller.currentUser.value,
                  onAvatarTap: controller.changeProfilePicture,
                ),
                const SizedBox(height: 24),
                _buildPersonalInfoSection(),
                const SizedBox(height: 24),
                _buildProfessionalInfoSection(),
                const SizedBox(height: 24),
                _buildAccountSettingsSection(),
                const SizedBox(height: 24),
                _buildSupportSection(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            Obx(
              () => ProfileField.name(
                value: controller.fullNameController.text,
                controller: controller.fullNameController,
                isEditing: controller.isEditing.value,
              ),
            ),
            const SizedBox(height: 12),
            ProfileField.email(
              value: controller.currentUser.value?.email ?? 'N/A',
              isEditing: false, // Email is not editable
            ),
            const SizedBox(height: 12),
            Obx(
              () => ProfileField.phone(
                value: controller.phoneController.text,
                controller: controller.phoneController,
                isEditing: controller.isEditing.value,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfessionalInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Professional Information',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            Obx(
              () => ProfileField.multiline(
                label: AppStrings.specialization,
                value: controller.specializationController.text,
                controller: controller.specializationController,
                isEditing: controller.isEditing.value,
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => ProfileField(
                label: AppStrings.yearsExperience,
                value: controller.yearsExperienceController.text,
                controller: controller.yearsExperienceController,
                isEditing: controller.isEditing.value,
              ),
            ),
            const SizedBox(height: 12),
            ProfileField(
              label: AppStrings.licenseNumber,
              value: controller.currentUser.value?.licenseNumber ?? 'N/A',
              isEditing: false, // Not editable
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountSettingsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Account Settings',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(
                Icons.lock_outline,
                color: AppColors.textSecondary,
              ),
              title: const Text('Change Password'),
              subtitle: const Text('Update your account password'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.changePassword,
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text('Logout'),
              subtitle: const Text('Sign out of your account'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.showLogoutDialog,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Support & Feedback',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(
                Icons.feedback_outlined,
                color: AppColors.textSecondary,
              ),
              title: const Text('Submit Feedback'),
              subtitle: const Text('Share your thoughts and suggestions'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.navigateToFeedback,
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.report_problem_outlined,
                color: AppColors.textSecondary,
              ),
              title: const Text('Report an Issue'),
              subtitle: const Text('Report technical problems or bugs'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.navigateToComplaint,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}
