import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/services/api_service.dart';
import '../../../../../core/services/auth_service.dart';
import '../../../../../core/services/logger_service.dart';
import '../../../../../core/models/user.dart';
import '../../../../../routes/app_routes.dart';

class PatientProfileViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // Form controllers
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController emergencyContactController =
      TextEditingController();
  final TextEditingController medicalHistoryController =
      TextEditingController();
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmNewPasswordController =
      TextEditingController();

  // Observable properties
  final RxBool isLoading = false.obs;
  final RxBool isEditing = false.obs;
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxString selectedGender = ''.obs;
  final RxString selectedBloodType = ''.obs;
  final RxBool notificationsEnabled = true.obs;
  final RxBool emailNotificationsEnabled = true.obs;
  final RxString profileVisibility = 'standard'.obs;

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _authService.currentUser;
    _initializeControllers();
  }

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    ageController.dispose();
    emergencyContactController.dispose();
    medicalHistoryController.dispose();
    super.onClose();
  }

  /// Initialize form controllers with user data
  void _initializeControllers() {
    final user = currentUser.value;
    if (user != null) {
      fullNameController.text = user.fullName;
      emailController.text = user.email;
      phoneController.text = user.phone ?? '';
      ageController.text = user.age?.toString() ?? '';
      emergencyContactController.text = user.emergencyContact ?? '';
      medicalHistoryController.text = user.medicalHistory ?? '';
      selectedGender.value = user.gender ?? '';
      selectedBloodType.value = user.bloodType ?? '';
      notificationsEnabled.value = user.notificationsEnabled;
      emailNotificationsEnabled.value = user.emailNotificationsEnabled;
      profileVisibility.value = user.profileVisibility;
    }
  }

  /// Enable profile editing
  void enableEditing() {
    isEditing.value = true;
  }

  /// Save profile changes
  Future<void> saveProfile() async {
    try {
      isLoading.value = true;

      final updateData = {
        'full_name': fullNameController.text.trim(),
        'phone': phoneController.text.trim(),
        'age':
            ageController.text.isEmpty
                ? null
                : int.tryParse(ageController.text),
        'gender': selectedGender.value.isEmpty ? null : selectedGender.value,
        'blood_type':
            selectedBloodType.value.isEmpty ? null : selectedBloodType.value,
        'emergency_contact':
            emergencyContactController.text.trim().isEmpty
                ? null
                : emergencyContactController.text.trim(),
        'medical_history':
            medicalHistoryController.text.trim().isEmpty
                ? null
                : medicalHistoryController.text.trim(),
      };

      final success = await _authService.updateProfile(updateData);

      if (success) {
        isEditing.value = false;
        currentUser.value = _authService.currentUser;
        Get.snackbar(
          AppStrings.success,
          'Profile updated successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Failed to update profile',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Change profile picture
  Future<void> changeProfilePicture() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;
      Get.find<LoggerService>().d(
        'Picked profile image: ${image.path}',
        tag: 'PatientProfile',
      );
      isLoading.value = true;
      final success = await _authService.uploadProfilePicture(image);
      if (success) {
        currentUser.value = _authService.currentUser;
      }
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to pick image');
    } finally {
      isLoading.value = false;
    }
  }

  /// Change password
  void changePassword() {
    currentPasswordController.clear();
    newPasswordController.clear();
    confirmNewPasswordController.clear();
    Get.dialog(
      AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPasswordController,
              decoration: const InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: newPasswordController,
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmNewPasswordController,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: _submitPasswordChange,
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitPasswordChange() async {
    if (newPasswordController.text != confirmNewPasswordController.text) {
      Get.snackbar(AppStrings.error, 'Passwords do not match');
      return;
    }
    if (!_authService.isPasswordStrong(newPasswordController.text)) {
      Get.snackbar(AppStrings.error, 'New password is not strong enough');
      return;
    }
    try {
      isLoading.value = true;
      final success = await _authService.changePassword(
        currentPassword: currentPasswordController.text,
        newPassword: newPasswordController.text,
      );
      if (success) {
        Get.back();
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }

  /// Notification settings
  void notificationSettings() {
    Get.dialog(
      AlertDialog(
        title: const Text('Notification Settings'),
        content: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: const Text('Push Notifications'),
                value: notificationsEnabled.value,
                onChanged: (v) => notificationsEnabled.value = v,
              ),
              SwitchListTile(
                title: const Text('Email Notifications'),
                value: emailNotificationsEnabled.value,
                onChanged: (v) => emailNotificationsEnabled.value = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => _savePreferences({
              'notifications_enabled': notificationsEnabled.value,
              'email_notifications_enabled': emailNotificationsEnabled.value,
            }),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  /// Privacy settings
  void privacySettings() {
    Get.dialog(
      AlertDialog(
        title: const Text('Privacy Settings'),
        content: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text('Standard'),
                subtitle: const Text('Visible to your assigned doctor'),
                value: 'standard',
                groupValue: profileVisibility.value,
                onChanged: (v) => profileVisibility.value = v!,
              ),
              RadioListTile<String>(
                title: const Text('Private'),
                subtitle: const Text(
                  'Hidden from doctor search; your assigned doctor still has access',
                ),
                value: 'private',
                groupValue: profileVisibility.value,
                onChanged: (v) => profileVisibility.value = v!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => _savePreferences({
              'profile_visibility': profileVisibility.value,
            }),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _savePreferences(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      final success = await _authService.updatePreferences(data);
      if (success) {
        currentUser.value = _authService.currentUser;
        Get.back();
        Get.snackbar(
          AppStrings.success,
          'Preferences saved',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Send feedback
  void sendFeedback() {
    Get.toNamed(AppRoutes.provideFeedback);
  }

  /// Show help
  void showHelp() {
    Get.toNamed(AppRoutes.help);
  }

  /// Show about
  void showAbout() {
    Get.dialog(
      AlertDialog(
        title: const Text('About ECG Analysis'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: ${AppStrings.appVersion}'),
            const SizedBox(height: 8),
            const Text(AppStrings.appDescription),
            const SizedBox(height: 16),
            const Text(
              'This app uses AI to analyze ECG images and provides preliminary results. Always consult with a healthcare professional for accurate diagnosis.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  /// Logout
  void logout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _authService.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
