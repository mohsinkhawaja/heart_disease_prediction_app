import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/services/auth_service.dart';
import '../../../../../core/services/api_service.dart';
import '../../../../../core/services/logger_service.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../core/models/user.dart';
import '../../../../../core/models/ecg_record.dart';
import '../../../../../routes/app_routes.dart';

class PatientDashboardStats {
  final ECGRecordsStats ecgRecords;
  final ConsultationsStats consultations;

  PatientDashboardStats({
    required this.ecgRecords,
    required this.consultations,
  });

  factory PatientDashboardStats.fromJson(Map<String, dynamic> json) {
    return PatientDashboardStats(
      ecgRecords: ECGRecordsStats.fromJson(json['ecg_records'] ?? {}),
      consultations: ConsultationsStats.fromJson(json['consultations'] ?? {}),
    );
  }
}

class ECGRecordsStats {
  final int total;
  final int pendingReview;
  final int reviewed;
  final DateTime? latestUpload;

  ECGRecordsStats({
    required this.total,
    required this.pendingReview,
    required this.reviewed,
    this.latestUpload,
  });

  factory ECGRecordsStats.fromJson(Map<String, dynamic> json) {
    return ECGRecordsStats(
      total: json['total'] ?? 0,
      pendingReview: json['pending_review'] ?? 0,
      reviewed: json['reviewed'] ?? 0,
      latestUpload:
          json['latest_upload'] != null
              ? DateTime.parse(json['latest_upload'])
              : null,
    );
  }
}

class ConsultationsStats {
  final int doctorsConsulted;

  ConsultationsStats({required this.doctorsConsulted});

  factory ConsultationsStats.fromJson(Map<String, dynamic> json) {
    return ConsultationsStats(doctorsConsulted: json['doctors_consulted'] ?? 0);
  }
}

class PatientDashboardViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final ApiService _apiService = Get.find<ApiService>();
  final LoggerService _logger = Get.find<LoggerService>();

  // Observable properties
  final RxBool isLoading = false.obs;
  final Rx<User?> currentUser = Rx<User?>(null);
  final Rx<PatientDashboardStats?> dashboardStats = Rx<PatientDashboardStats?>(
    null,
  );
  final RxList<ECGRecord> recentActivities = <ECGRecord>[].obs;
  // final RxInt currentTabIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _authService.currentUser;
    loadDashboardData();
  }

  /// Load dashboard data
  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;

      // Load dashboard stats
      await _loadDashboardStats();

      // Load recent activities
      await _loadRecentActivities();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load dashboard data',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Load dashboard statistics
  Future<void> _loadDashboardStats() async {
    try {
      final response = await _apiService.getPatientDashboardStats();
      dashboardStats.value = PatientDashboardStats.fromJson(response);
    } catch (e, st) {
      _logger.e(
        'Error loading dashboard stats',
        tag: 'PatientDashboardVM',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Load recent ECG activities
  Future<void> _loadRecentActivities() async {
    try {
      final response = await _apiService.getEcgRecords(skip: 0, limit: 5);
      if (response['records'] != null) {
        final records =
            (response['records'] as List)
                .map((record) => ECGRecord.fromJson(record))
                .toList();
        recentActivities.value = records;
      }
    } catch (e, st) {
      _logger.e(
        'Error loading recent activities',
        tag: 'PatientDashboardVM',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Refresh dashboard data
  Future<void> refreshData() async {
    await loadDashboardData();
  }

  /// Navigation methods
  // Update these navigation methods
  void navigateToECGUpload() => Get.toNamed(AppRoutes.ecgUpload);
  void navigateToECGHistory() => Get.toNamed(AppRoutes.consultationHistory);
  void navigateToConsultations() => Get.toNamed(AppRoutes.consultationHistory);
  void navigateToFindDoctors() => Get.toNamed(AppRoutes.findDoctors);
  void navigateToReports() => Get.toNamed(AppRoutes.consultationHistory);
  void navigateToECGDetails(int recordId) =>
      Get.toNamed(AppRoutes.ecgResults, arguments: {'recordId': recordId});
  void navigateToSubmitComplaint() => Get.toNamed(AppRoutes.submitComplaint);
  void navigateToProvideFeedback() => Get.toNamed(AppRoutes.provideFeedback);

  void showNotifications() {
    Get.snackbar(
      'Notifications',
      'No new notifications',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Show emergency options
  void showEmergencyOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Emergency Options',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.phone, color: Colors.red),
              title: const Text('Call Emergency Services'),
              subtitle: const Text('Call 911 or local emergency number'),
              onTap: () {
                Get.back();
                _callEmergency();
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_hospital, color: Colors.blue),
              title: const Text('Find Nearest Hospital'),
              subtitle: const Text('Locate nearby medical facilities'),
              onTap: () {
                Get.back();
                _openHospitalFinder();
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite, color: Colors.orange),
              title: const Text('Emergency ECG'),
              subtitle: const Text('Quick ECG analysis for emergency'),
              onTap: () {
                Get.back();
                navigateToECGUpload();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _callEmergency() async {
    const numbers = ['911', '112']; // Fallback list
    for (final n in numbers) {
      final uri = Uri.parse('tel:$n');
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          return;
        }
      } catch (_) {}
    }
    Get.snackbar(
      'Error',
      'No dialer available',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> _openHospitalFinder() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/hospital+near+me',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        'Error',
        'Unable to open maps',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Handle tab changes
  // void onTabChanged(int index) {
  //   currentTabIndex.value = index;

  //   switch (index) {
  //     case 0:
  //       // Already on dashboard
  //       break;
  //     case 1:
  //       navigateToECGUpload();
  //       break;
  //     case 2:
  //       navigateToECGHistory();
  //       break;
  //     case 3:
  //       Get.toNamed(AppRoutes.patientProfile);
  //       break;
  //   }
  // }
}
