import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend/core/services/logger_service.dart';

import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/models/user.dart';
import '../../../../../core/services/auth_service.dart';
import '../../../../../routes/app_routes.dart';

class PatientHomeViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxInt currentTabIndex = 0.obs;

  // Report customization form controllers / state
  final GlobalKey<FormState> reportFormKey = GlobalKey<FormState>();
  final TextEditingController reportNameController = TextEditingController();
  final TextEditingController reportAgeController = TextEditingController();
  final TextEditingController reportDateController = TextEditingController();
  final TextEditingController reportAdditionalInfoController =
      TextEditingController();
  final RxString reportGender = ''.obs; // male/female/other

  // Stored overrides to be sent with report generation
  Map<String, dynamic> reportOverrides = {};

  @override
  void onInit() {
    super.onInit();
    // Fetch the current user on initialization to display their name
    currentUser.value = _authService.currentUser;
  }

  /// Handles tab changes in the bottom navigation bar
  void onTabChanged(int index) {
    // Only update index if we're staying on the home tab
    if (index == 0) {
      currentTabIndex.value = index;
      return;
    }

    // For other tabs, navigate to the appropriate screen
    switch (index) {
      case 0:
        // We're already on home tab
        break;
      case 1:
        // ECG Analysis tab
        Get.toNamed(AppRoutes.ecgUpload);
        break;
      case 2:
        // History tab
        Get.toNamed(AppRoutes.consultationHistory);
        break;
      case 3:
        // Profile tab
        Get.toNamed(AppRoutes.patientProfile);
        break;
    }
  }

  /// Navigates to the patient dashboard from the menu
  void navigateToDashboard() {
    Get.toNamed(AppRoutes.patientDashboard);
  }

  /// Opens the camera for ECG upload
  void openCamera() {
    Get.toNamed(AppRoutes.ecgUpload);
  }

  /// Opens the gallery for ECG upload
  void openGallery() {
    _pickImageFromGallery();
  }

  /// Show a confirmation dialog for logging out
  void showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text(AppStrings.confirmLogout),
        content: const Text(
          'Are you sure you want to log out of your account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // Close the dialog
              _authService.logout();
            },
            child: const Text(AppStrings.logout),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;
      Get.find<LoggerService>().d(
        'Selected image: ${image.path}',
        tag: 'PatientHome',
      );
      // Navigate to upload screen with selected file path
      Get.toNamed(AppRoutes.ecgUpload, arguments: {'filePath': image.path});
      Get.snackbar(
        AppStrings.success,
        'Image selected. Proceed to upload.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Failed to pick image',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void showNotifications() {
    Get.snackbar(
      AppStrings.info,
      'No notifications yet',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Pick a date for report date override
  Future<void> pickReportDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      reportDateController.text = picked.toIso8601String().split('T').first;
    }
  }

  /// Save current form fields into overrides map
  void saveReportOverrides() {
    reportOverrides = {
      if (reportNameController.text.trim().isNotEmpty)
        'patient_name_override': reportNameController.text.trim(),
      if (reportAgeController.text.trim().isNotEmpty)
        'age_override': int.tryParse(reportAgeController.text.trim()),
      if (reportGender.value.isNotEmpty) 'gender_override': reportGender.value,
      if (reportDateController.text.trim().isNotEmpty)
        'report_date': reportDateController.text.trim(),
      if (reportAdditionalInfoController.text.trim().isNotEmpty)
        'additional_info': reportAdditionalInfoController.text.trim(),
    };
    Get.snackbar(
      AppStrings.success,
      'Report info saved. It will apply to next generated report.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Provide overrides when generating a report elsewhere
  Map<String, dynamic> getCurrentReportOverrides() =>
      Map<String, dynamic>.from(reportOverrides);

  @override
  void onClose() {
    reportNameController.dispose();
    reportAgeController.dispose();
    reportDateController.dispose();
    reportAdditionalInfoController.dispose();
    super.onClose();
  }
}
