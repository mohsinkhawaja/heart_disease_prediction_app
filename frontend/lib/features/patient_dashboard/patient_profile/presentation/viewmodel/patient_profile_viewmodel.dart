import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/services/auth_service.dart';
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

  // Observable properties
  final RxBool isLoading = false.obs;
  final RxBool isEditing = false.obs;
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxString selectedGender = ''.obs;
  final RxString selectedBloodType = ''.obs;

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
  void changeProfilePicture() {
    Get.snackbar(
      AppStrings.info,
      'Profile picture feature coming soon',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Change password
  void changePassword() {
    Get.dialog(
      AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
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
            onPressed: () {
              Get.back();
              Get.snackbar(
                AppStrings.info,
                'Password change simulation (implement controllers)',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  /// Notification settings
  void notificationSettings() {
    Get.snackbar(
      AppStrings.info,
      'Notification settings feature coming soon',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Privacy settings
  void privacySettings() {
    Get.snackbar(
      AppStrings.info,
      'Privacy settings feature coming soon',
      snackPosition: SnackPosition.BOTTOM,
    );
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
