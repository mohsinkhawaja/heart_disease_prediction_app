import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/core/models/admin_dashboard_stats.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:frontend/core/services/logger_service.dart';

class AdminDashboardViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final AuthService _authService = Get.find<AuthService>();
  final LoggerService _logger = Get.find<LoggerService>();

  final RxBool isLoading = false.obs;
  final Rx<AdminDashboardStats?> dashboardStats = Rx<AdminDashboardStats?>(
    null,
  );
  final RxList<Map<String, dynamic>> pendingActions =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> recentActivities =
      <Map<String, dynamic>>[].obs;
  final RxBool hasNotifications = false.obs;
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxInt currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    try {
      // Set up the current user first
      currentUser.value = _authService.currentUser;

      // Verify admin access
      if (!_authService.isAdmin) {
        _logger.w('Not an admin user, redirecting...', tag: 'AdminDashboard');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.offAllNamed(AppRoutes.userTypeSelection);
        });
        return;
      }

      // Set up tab change listener
      ever(currentIndex, (index) {
        _logger.d('Tab index changed to: $index', tag: 'AdminDashboard');
        _handleTabChange();
      });

      // Start loading data
      _initializeData();
    } catch (e) {
      _logger.e('Error in onInit', tag: 'AdminDashboard', error: e);
      _handleInitializationError(e.toString());
    }
  }

  Future<void> _initializeData() async {
    try {
      // Initial data load
      await loadDashboardData();
    } catch (e) {
      _logger.e('Error loading initial data', tag: 'AdminDashboard', error: e);
      _handleInitializationError(e.toString());
    }
  }

  @override
  void onReady() {
    super.onReady();
    // Verify we're still on the right screen
    if (currentUser.value == null || !_authService.isAdmin) {
      _logger.w(
        'Invalid state in onReady, redirecting...',
        tag: 'AdminDashboard',
      );
      Get.offAllNamed(AppRoutes.userTypeSelection);
      return;
    }
  }

  void _handleInitializationError(String error) {
    _logger.e('Initialization error', tag: 'AdminDashboard', error: error);
    Get.snackbar(
      'Error',
      'Failed to initialize dashboard',
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
    // Use offAllNamed to clear the navigation stack
    Get.offAllNamed(AppRoutes.userTypeSelection);
  }

  @override
  void onClose() {
    // Clear any resources
    dashboardStats.value = null;
    pendingActions.clear();
    recentActivities.clear();
    super.onClose();
  }

  void _handleTabChange() {
    // Reset loading state when changing tabs
    isLoading.value = false;
  }

  Future<void> loadDashboardData() async {
    if (isLoading.value) {
      _logger.d(
        'Already loading dashboard data, skipping...',
        tag: 'AdminDashboard',
      );
      return;
    }

    try {
      _logger.i('Starting dashboard data load...', tag: 'AdminDashboard');
      isLoading.value = true;

      // Initialize with empty data to prevent null issues
      dashboardStats.value = AdminDashboardStats.fromJson({
        'users': {
          'total': 0,
          'doctors': 0,
          'patients': 0,
          'admins': 0,
          'pending_doctors': 0,
        },
        'ecg_records': {'total': 0, 'pending': 0, 'analyzed': 0, 'reviewed': 0},
        'complaints': {'total': 0, 'pending': 0, 'resolved': 0},
        'feedback': {'total': 0, 'positive': 0, 'negative': 0},
      });

      // First check connectivity
      final hasConnection = await _apiService.checkConnectivity();
      if (!hasConnection) {
        throw Exception('No internet connection');
      }

      _logger.d('Loading dashboard stats...', tag: 'AdminDashboard');

      // Load stats first
      await _loadDashboardStats().catchError((e) {
        _logger.e(
          'Error loading dashboard stats',
          tag: 'AdminDashboard',
          error: e,
        );
        return null;
      });

      // Then load the rest in parallel
      await Future.wait([
        _loadPendingActions().catchError((e) {
          _logger.e(
            'Error loading pending actions',
            tag: 'AdminDashboard',
            error: e,
          );
          pendingActions.value = [];
          return null;
        }),
        _loadRecentActivities().catchError((e) {
          _logger.e(
            'Error loading recent activities',
            tag: 'AdminDashboard',
            error: e,
          );
          recentActivities.value = [];
          return null;
        }),
      ], eagerError: false);

      _logger.i('Dashboard data load complete', tag: 'AdminDashboard');
      _checkNotifications();
    } catch (e) {
      _logger.e('Dashboard loading error', tag: 'AdminDashboard', error: e);
      String errorMessage = 'Failed to load some dashboard data';

      if (e.toString().contains('No internet connection')) {
        errorMessage = 'Network error. Please check your connection.';
      } else if (e is TimeoutException ||
          e.toString().contains('TimeoutException')) {
        errorMessage = 'Some data failed to load. Please refresh to try again.';
      }

      Get.snackbar(
        'Warning',
        errorMessage,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _logger.d('Finishing dashboard data load...', tag: 'AdminDashboard');
      isLoading.value = false;
      update(); // Ensure UI updates even if some data failed to load
    }
  }

  Future<void> _loadDashboardStats() async {
    try {
      // Check network connectivity first
      final hasConnection = await _apiService.checkConnectivity();
      if (!hasConnection) {
        throw Exception('No internet connection');
      }

      // Load dashboard stats
      final statsResponse = await _apiService.getAdminDashboardStats();
      dashboardStats.value = AdminDashboardStats.fromJson(statsResponse);
    } catch (e) {
      _logger.e(
        'Error loading dashboard stats',
        tag: 'AdminDashboard',
        error: e,
      );
      // Don't rethrow - let other data load continue
    }
  }

  Future<void> refreshDashboard() async {
    await loadDashboardData();
    Get.snackbar(
      'Refreshed',
      'Dashboard data updated',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> _loadPendingActions() async {
    try {
      pendingActions.clear();
      final pendingDoctorsResponse = await _apiService.getPendingDoctors();
      final pendingDoctors =
          (pendingDoctorsResponse as List)
              .map(
                (docJson) => {
                  'id': docJson['id'],
                  'title': 'Doctor Registration Pending',
                  'description':
                      '${docJson['full_name']} - ${docJson['specialization']}',
                  'icon': Icons.person_add,
                  'type': 'doctor_approval',
                  'urgent': true,
                },
              )
              .toList();
      pendingActions.addAll(pendingDoctors);
      // Pending complaints
      try {
        final complaints = await _apiService.getAllComplaints(
          statusFilter: 'pending',
          limit: 10,
        );
        if (complaints is Map && complaints['items'] is List) {
          for (final c in complaints['items']) {
            pendingActions.add({
              'id': c['id'],
              'title': 'Complaint Pending',
              'description': c['category'] ?? 'General',
              'icon': Icons.report_problem,
              'type': 'complaint',
              'urgent': (c['priority'] ?? 'normal') == 'high',
            });
          }
        }
      } catch (e) {
        _logger.w(
          'Failed to load pending complaints: $e',
          tag: 'AdminDashboard',
        );
      }
      // Unreviewed feedback
      try {
        final feedback = await _apiService.getAllFeedback(
          limit: 10,
          approvedOnly: false,
        );
        if (feedback is Map && feedback['items'] is List) {
          for (final f in feedback['items']) {
            if (!(f['approved'] ?? false)) {
              pendingActions.add({
                'id': f['id'],
                'title': 'Feedback Review Needed',
                'description': f['feedback_type'] ?? 'General',
                'icon': Icons.feedback,
                'type': 'feedback',
                'urgent': false,
              });
            }
          }
        }
      } catch (e) {
        _logger.w('Failed to load feedback: $e', tag: 'AdminDashboard');
      }
    } catch (e) {
      _logger.e(
        'Error loading pending actions',
        tag: 'AdminDashboard',
        error: e,
      );
    }
  }

  Future<void> _loadRecentActivities() async {
    // Implement a backend endpoint to fetch recent system activity (e.g., last 5 registrations, approvals, complaints)
    // For now, we will use mock data
    recentActivities.value = [
      {
        'title': 'Doctor Approved',
        'subtitle': 'Dr. Michael Chen registration approved',
        'time': '30 minutes ago',
        'icon': Icons.check_circle,
        'color': Colors.green,
        'type': 'approval',
      },
      {
        'title': 'Patient Registered',
        'subtitle': 'New patient: John Smith',
        'time': '1 hour ago',
        'icon': Icons.person_add,
        'color': Colors.blue,
        'type': 'registration',
      },
      {
        'title': 'Report Generated',
        'subtitle': 'Monthly system report created',
        'time': '2 hours ago',
        'icon': Icons.description,
        'color': Colors.purple,
        'type': 'report',
      },
      {
        'title': 'Complaint Resolved',
        'subtitle': 'Ticket #1230 marked as resolved',
        'time': '3 hours ago',
        'icon': Icons.check,
        'color': Colors.orange,
        'type': 'complaint',
      },
      {
        'title': 'System Backup',
        'subtitle': 'Database backup completed',
        'time': '5 hours ago',
        'icon': Icons.backup,
        'color': Colors.indigo,
        'type': 'backup',
      },
    ];
  }

  void _checkNotifications() {
    hasNotifications.value = pendingActions.isNotEmpty;
  }

  Future<void> handleMenuAction(String action) async {
    switch (action) {
      case 'settings':
        Get.toNamed(AppRoutes.settings);
        break;
      case 'backup':
        initiateBackup();
        break;
      case 'reports':
        Get.toNamed(AppRoutes.systemReports);
        break;
      case 'logout':
        await _authService.logout();
        break;
    }
  }

  void showNotifications() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'System Notifications',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('No notifications yet.'),
            const SizedBox(height: 20),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void handlePendingAction(Map<String, dynamic> action) {
    switch (action['type']) {
      case 'doctor_approval':
        Get.toNamed(AppRoutes.doctorApproval);
        break;
      case 'complaint':
        Get.toNamed(AppRoutes.complaintManagement);
        break;
      case 'system':
        if (action['title'].contains('Backup')) {
          initiateBackup();
        } else {
          navigateToSettings();
        }
        break;
    }
  }

  void handleActivityTap(Map<String, dynamic> activity) {
    switch (activity['type']) {
      case 'approval':
        navigateToDoctorManagement();
        break;
      case 'registration':
        navigateToPatientManagement();
        break;
      case 'report':
        navigateToSystemReports();
        break;
      case 'complaint':
        navigateToComplaints();
        break;
      case 'backup':
        navigateToSettings();
        break;
      default:
        Get.snackbar(
          'Info',
          'Viewing ${activity['title']}...',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
        );
    }
  }

  void viewAllPendingActions() {
    Get.toNamed(AppRoutes.doctorApproval);
  }

  void viewAllActivities() {
    // No dedicated activity-log screen exists; System Reports is the closest
    // existing overview of admin-relevant activity.
    Get.toNamed(AppRoutes.systemReports);
  }

  void navigateToPatientManagement() => Get.toNamed(AppRoutes.userManagement);
  void navigateToDoctorManagement() => Get.toNamed(AppRoutes.doctorApproval);
  void navigateToPendingApprovals() => Get.toNamed(AppRoutes.doctorApproval);
  void navigateToReportsManagement() {
    // Total Reports = ECG Reports, not System Reports
    Get.toNamed(AppRoutes.ecgReportsManagement);
  }

  void navigateToDoctorApprovals() => Get.toNamed(AppRoutes.doctorApproval);
  void navigateToUserManagement() => Get.toNamed(AppRoutes.userManagement);
  void navigateToComplaints() => Get.toNamed(AppRoutes.complaintManagement);
  void navigateToSystemReports() => Get.toNamed(AppRoutes.systemReports);
  void navigateToSettings() => Get.toNamed(AppRoutes.settings);
  void initiateBackup() {
    final timestamp = DateTime.now().toIso8601String();
    Get.snackbar(
      'Backup Started',
      'Backup requested at $timestamp (simulation)',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
    // In future: call backend endpoint like /api/admin/system/backup
  }

  void onTabChanged(int index) {
    _logger.d('Tab changed to index: $index', tag: 'AdminDashboard');

    // Only update index if we're staying on the dashboard
    if (index == 0) {
      currentIndex.value = index;
      return;
    }

    switch (index) {
      case 0: // Dashboard
        // We're already here
        break;
      case 1: // Users
        _logger.d('Navigating to user management', tag: 'AdminDashboard');
        Get.toNamed(AppRoutes.userManagement);
        break;
      case 2: // Doctors
        _logger.d('Navigating to doctor approval', tag: 'AdminDashboard');
        Get.toNamed(AppRoutes.doctorApproval);
        break;
      case 3: // Reports
        _logger.d('Navigating to system reports', tag: 'AdminDashboard');
        Get.toNamed(AppRoutes.systemReports);
        break;
      case 4: // Settings
        _logger.d('Navigating to settings', tag: 'AdminDashboard');
        Get.toNamed(AppRoutes.settings);
        break;
    }
  }
}
