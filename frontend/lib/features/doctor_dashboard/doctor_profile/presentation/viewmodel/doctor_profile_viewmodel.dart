// frontend/features/doctor_dashboard/doctor_profile/presentation/viewmodel/doctor_profile_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend/core/services/logger_service.dart';

class DoctorProfileViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  // final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxBool isEditing = false.obs;
  final Rx<User?> currentUser = Rx<User?>(null);

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController specializationController =
      TextEditingController();
  final TextEditingController yearsExperienceController =
      TextEditingController();
  final TextEditingController educationController = TextEditingController();
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmNewPasswordController =
      TextEditingController();

  final RxBool obscureCurrentPassword = true.obs;
  final RxBool obscureNewPassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _authService.currentUser;
    _initializeControllers();
  }

  void _initializeControllers() {
    final user = currentUser.value;
    if (user != null) {
      fullNameController.text = user.fullName;
      phoneController.text = user.phone ?? '';
      specializationController.text = user.specialization ?? '';
      yearsExperienceController.text = user.yearsExperience?.toString() ?? '';
      educationController.text = user.education ?? '';
    }
  }

  void enableEditing() {
    isEditing.value = true;
  }

  Future<void> saveProfile() async {
    try {
      isLoading.value = true;
      final updateData = {
        'full_name': fullNameController.text,
        'phone': phoneController.text,
        'specialization': specializationController.text,
        'years_experience': int.tryParse(yearsExperienceController.text),
        'education': educationController.text,
      };

      final success = await _authService.updateProfile(updateData);
      if (success) {
        isEditing.value = false;
        currentUser.value = _authService.currentUser;
      }
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to update profile');
    } finally {
      isLoading.value = false;
    }
  }

  void changePassword() {
    Get.dialog(
      AlertDialog(
        title: const Text('Change Password'),
        content: Form(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField.password(
                controller: currentPasswordController,
                label: 'Current Password',
                validator:
                    (value) =>
                        value!.isEmpty ? 'Current password is required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField.password(
                controller: newPasswordController,
                label: 'New Password',
                validator: (value) => _validateNewPassword(value),
              ),
              const SizedBox(height: 16),
              CustomTextField.password(
                controller: confirmNewPasswordController,
                label: 'Confirm New Password',
                validator: (value) => _validateConfirmNewPassword(value),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: _submitPasswordChange,
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) return 'New password is required';
    if (!_authService.isPasswordStrong(value)) {
      return 'Password is not strong enough';
    }
    return null;
  }

  String? _validateConfirmNewPassword(String? value) {
    if (value == null || value.isEmpty) return 'Confirmation is required';
    if (value != newPasswordController.text) return 'Passwords do not match';
    return null;
  }

  Future<void> _submitPasswordChange() async {
    try {
      isLoading.value = true;
      final success = await _authService.changePassword(
        currentPassword: currentPasswordController.text,
        newPassword: newPasswordController.text,
      );
      if (success) {
        Get.back();
        Get.snackbar(AppStrings.success, AppStrings.passwordChanged);
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> showLogoutDialog() async {
    await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to log out of your account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back(result: true);
              _authService.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> changeProfilePicture() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;
      Get.find<LoggerService>().d(
        'Picked profile image: ${image.path}',
        tag: 'DoctorProfile',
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

  void navigateToFeedback() {
    Get.toNamed(AppRoutes.doctorFeedback);
  }

  void navigateToComplaint() {
    Get.toNamed(AppRoutes.doctorComplaint);
  }
}
