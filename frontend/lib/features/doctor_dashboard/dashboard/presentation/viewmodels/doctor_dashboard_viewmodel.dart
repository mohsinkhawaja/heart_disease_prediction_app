// frontend/features/doctor_dashboard/presentation/viewmodel/doctor_dashboard_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/core/services/logger_service.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/models/ecg_record.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/routes/app_routes.dart';

class DoctorDashboardViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final AuthService _authService = Get.find<AuthService>();
  final LoggerService _logger = Get.find<LoggerService>();

  final RxBool isLoading = false.obs;
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxInt pendingReviews = 0.obs;
  final RxInt totalPatients = 0.obs;
  final RxList<ECGRecord> urgentCases = <ECGRecord>[].obs;

  final RxInt currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _authService.currentUser;
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;
      final statsResponse = await _apiService.getDoctorDashboardStats();
      _updateStats(statsResponse);
      await _loadUrgentCases();
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to load dashboard data');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshDashboard() async {
    await loadDashboardData();
    Get.snackbar(
      'Refreshed',
      'Dashboard data updated',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _updateStats(Map<String, dynamic> statsResponse) {
    // Backend returns: reviews.pending, patients.assigned
    pendingReviews.value = statsResponse['reviews']?['pending'] ?? 0;
    totalPatients.value = statsResponse['patients']?['assigned'] ?? 0;

    _logger.d(
      'Stats updated: pending=${pendingReviews.value}, patients=${totalPatients.value}',
      tag: 'DoctorDashboardVM',
    );
  }

  Future<void> _loadUrgentCases() async {
    try {
      final response = await _apiService.getPendingEcgReviews(
        priority: 'urgent',
      );
      final cases =
          (response['records'] as List)
              .map((e) => ECGRecord.fromJson(e))
              .toList();
      urgentCases.value = cases;
    } catch (e, st) {
      _logger.e(
        'Error loading urgent cases',
        tag: 'DoctorDashboardVM',
        error: e,
        stackTrace: st,
      );
    }
  }

  void onTabChanged(int index) {
    currentIndex.value = index;
    switch (index) {
      case 0:
        // Already on dashboard
        break;
      case 1:
        Get.toNamed(AppRoutes.patientList);
        break;
      case 2:
        Get.toNamed(AppRoutes.pendingReviews);
        break;
      case 3:
        Get.toNamed(AppRoutes.doctorPrescriptions);
        break;
      case 4:
        Get.toNamed(AppRoutes.doctorProfile);
        break;
    }
  }

  Future<void> showLogoutDialog() async {
    final confirmed =
        await Get.dialog<bool>(
          AlertDialog(
            title: const Text(AppStrings.confirmLogout),
            content: const Text('Are you sure you want to log out?'),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text(AppStrings.cancel),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: true),
                child: const Text(AppStrings.logout),
              ),
            ],
          ),
        ) ??
        false;
    if (confirmed) {
      await _authService.logout();
    }
  }

  void navigateToReview(int recordId) {
    Get.toNamed(AppRoutes.ecgReview, arguments: recordId);
  }
}
