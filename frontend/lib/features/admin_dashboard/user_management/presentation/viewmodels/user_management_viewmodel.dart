// frontend/features/admin_dashboard/user_management/presentation/viewmodel/user_management_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/constants/app_colors.dart';

class UserManagementViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxList<User> userList = <User>[].obs;
  final RxString selectedUserType = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      isLoading.value = true;
      print('UserManagement: Fetching users...');
      print(
        'UserManagement: Filters - userType: ${selectedUserType.value}, search: ${searchQuery.value}',
      );

      final response = await _apiService.getAllUsers(
        userType:
            selectedUserType.value.isEmpty ? null : selectedUserType.value,
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
      );

      if (response == null) {
        print('UserManagement: Response is null');
        userList.value = [];
        return;
      }

      final users = <User>[];
      for (final userJson in (response as List)) {
        try {
          print('UserManagement: Processing user: $userJson');
          final user = User.fromJson(userJson as Map<String, dynamic>);
          users.add(user);
        } catch (e) {
          print('UserManagement: Failed to parse user: $e');
          print('UserManagement: Problematic JSON: $userJson');
        }
      }

      print('UserManagement: Found ${users.length} users');
      userList.value = users;
    } on ApiException catch (e) {
      print('UserManagement: ApiException - ${e.message}');
      Get.snackbar(AppStrings.error, e.message);
      userList.value = [];
    } catch (e, stackTrace) {
      print('UserManagement: Error - $e');
      print('UserManagement: StackTrace - $stackTrace');
      Get.snackbar(AppStrings.error, 'Failed to fetch users: $e');
      userList.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deactivateUser(int userId) async {
    try {
      final confirmed = await _showConfirmActionDialog(
        title: 'Deactivate User',
        message: 'Are you sure you want to deactivate this user?',
        confirmText: 'Deactivate',
      );
      if (confirmed) {
        isLoading.value = true;
        final response = await _apiService.deactivateUser(userId);
        if (response['message'] != null) {
          Get.snackbar(AppStrings.success, response['message']);
          fetchUsers(); // Refresh the list
        }
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> activateUser(int userId) async {
    try {
      final confirmed = await _showConfirmActionDialog(
        title: 'Activate User',
        message: 'Are you sure you want to activate this user?',
        confirmText: 'Activate',
      );
      if (confirmed) {
        isLoading.value = true;
        final response = await _apiService.activateUser(userId);
        if (response['message'] != null) {
          Get.snackbar(AppStrings.success, response['message']);
          fetchUsers();
        }
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteUser(int userId) async {
    final confirmed = await _showConfirmActionDialog(
      title: 'Confirm Deletion',
      message:
          'Are you sure you want to delete this user? This action cannot be undone.',
      confirmText: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      try {
        isLoading.value = true;
        final response = await _apiService.deleteUser(userId);
        if (response['message'] != null) {
          Get.snackbar(AppStrings.success, response['message']);
          fetchUsers();
        }
      } on ApiException catch (e) {
        Get.snackbar(AppStrings.error, e.message);
      } finally {
        isLoading.value = false;
      }
    }
  }

  Future<bool> _showConfirmActionDialog({
    required String title,
    required String message,
    required String confirmText,
    bool isDestructive = false,
  }) async {
    return await Get.dialog<bool>(
          AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isDestructive ? AppColors.error : AppColors.primary,
                ),
                child: Text(confirmText),
              ),
            ],
          ),
        ) ??
        false;
  }
}
