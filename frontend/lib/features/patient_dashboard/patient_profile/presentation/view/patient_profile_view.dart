import 'package:flutter/material.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/patient_dashboard/patient_profile/widgets/profile_field.dart';
import 'package:frontend/features/patient_dashboard/patient_profile/widgets/profile_header.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_strings.dart';
import '../viewmodel/patient_profile_viewmodel.dart';

class PatientProfileView extends GetView<PatientProfileViewModel> {
  const PatientProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.patient(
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
        backgroundColor: AppColors.background,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Header
                ProfileHeader(
                  user: controller.currentUser.value,
                  onAvatarTap: controller.changeProfilePicture,
                ),

                const SizedBox(height: 24),

                // Personal Information Section
                _buildPersonalInfoSection(),

                const SizedBox(height: 24),

                // Medical Information Section
                _buildMedicalInfoSection(),

                const SizedBox(height: 24),

                // Account Settings Section
                _buildAccountSettingsSection(),

                const SizedBox(height: 24),

                // Actions Section
                _buildActionsSection(),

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
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => ProfileField(
                label: AppStrings.fullName,
                value: controller.fullNameController.text,
                controller: controller.fullNameController,
                isEditing: controller.isEditing.value,
                icon: Icons.person_outline,
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => ProfileField(
                label: AppStrings.email,
                value: controller.emailController.text,
                controller: controller.emailController,
                isEditing: false, // Email should not be editable
                icon: Icons.email_outlined,
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => ProfileField(
                label: AppStrings.phoneNumber,
                value: controller.phoneController.text,
                controller: controller.phoneController,
                isEditing: controller.isEditing.value,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => ProfileField(
                      label: AppStrings.age,
                      value: controller.ageController.text,
                      controller: controller.ageController,
                      isEditing: controller.isEditing.value,
                      icon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: Obx(() => _buildGenderDropdown())),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppStrings.gender,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        if (controller.isEditing.value)
          DropdownButtonFormField<String>(
            initialValue:
                controller.selectedGender.value.isEmpty
                    ? null
                    : controller.selectedGender.value,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
            ),
            items:
                ['male', 'female', 'other']
                    .map(
                      (gender) => DropdownMenuItem(
                        value: gender,
                        child: Text(GetUtils.capitalize(gender) ?? ''),
                      ),
                    )
                    .toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectedGender.value = value;
              }
            },
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Text(
                  controller.selectedGender.value.isEmpty
                      ? 'Not specified'
                      : GetUtils.capitalize(controller.selectedGender.value) ??
                          '',
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMedicalInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Medical Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() => _buildBloodTypeDropdown()),
            const SizedBox(height: 12),
            Obx(
              () => ProfileField(
                label: AppStrings.emergencyContact,
                value: controller.emergencyContactController.text,
                controller: controller.emergencyContactController,
                isEditing: controller.isEditing.value,
                icon: Icons.contact_emergency_outlined,
                maxLines: 2,
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => ProfileField(
                label: AppStrings.medicalHistory,
                value: controller.medicalHistoryController.text,
                controller: controller.medicalHistoryController,
                isEditing: controller.isEditing.value,
                icon: Icons.medical_information_outlined,
                maxLines: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBloodTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppStrings.bloodType,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        if (controller.isEditing.value)
          DropdownButtonFormField<String>(
            initialValue:
                controller.selectedBloodType.value.isEmpty
                    ? null
                    : controller.selectedBloodType.value,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.bloodtype_outlined),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
            ),
            items:
                ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                    .map(
                      (type) =>
                          DropdownMenuItem(value: type, child: Text(type)),
                    )
                    .toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectedBloodType.value = value;
              }
            },
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.bloodtype_outlined,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Text(
                  controller.selectedBloodType.value.isEmpty
                      ? 'Not specified'
                      : controller.selectedBloodType.value,
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
      ],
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
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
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
              leading: const Icon(
                Icons.notifications_outlined,
                color: AppColors.textSecondary,
              ),
              title: const Text('Notification Settings'),
              subtitle: const Text('Manage your notification preferences'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.notificationSettings,
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.privacy_tip_outlined,
                color: AppColors.textSecondary,
              ),
              title: const Text('Privacy Settings'),
              subtitle: const Text('Control your data privacy'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.privacySettings,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(
                Icons.feedback_outlined,
                color: AppColors.info,
              ),
              title: const Text('Send Feedback'),
              subtitle: const Text('Help us improve the app'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.sendFeedback,
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.help_outline, color: AppColors.info),
              title: const Text('Help & Support'),
              subtitle: const Text('Get help with the app'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.showHelp,
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline, color: AppColors.info),
              title: const Text('About'),
              subtitle: const Text('App version and information'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.showAbout,
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text('Logout'),
              subtitle: const Text('Sign out of your account'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: controller.logout,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}
