import 'package:flutter/material.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/features/patient_dashboard/widgets/dashboard_card.dart';
import 'package:frontend/features/patient_dashboard/widgets/quick_action_card.dart';
import 'package:frontend/features/patient_dashboard/widgets/recent_activity_card.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/shared_widgets/loading_overlay.dart';
import '../viewmodel/patient_dashboard_viewmodel.dart';

class PatientDashboardView extends GetView<PatientDashboardViewModel> {
  const PatientDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.patient(
        title: AppStrings.dashboard,
        backgroundColor: AppColors.patient,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: controller.showNotifications,
          ),
        ],
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.refreshData,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Section
                  _buildWelcomeSection(),

                  const SizedBox(height: 24),

                  // Stats Cards
                  _buildStatsSection(),

                  const SizedBox(height: 24),

                  // Quick Actions
                  _buildQuickActionsSection(),

                  const SizedBox(height: 24),

                  // Recent Activity
                  _buildRecentActivitySection(),

                  const SizedBox(height: 80), // Space for bottom nav
                ],
              ),
            ),
          ),
        ),
      ),
      // bottomNavigationBar: Obx(() => CustomBottomNavigationBar.patient(
      //       currentIndex: controller.currentTabIndex.value,
      //       onTap: controller.onTabChanged,
      //     )),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.navigateToECGUpload,
        backgroundColor: AppColors.heartRate,
        tooltip: 'Upload ECG',
        child: const Icon(Icons.add_a_photo, color: AppColors.surface),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Obx(() {
      final user = controller.currentUser.value;
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.patient, AppColors.primaryLight],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.fullName ?? 'Patient',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Take care of your heart health',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(Icons.favorite, color: Colors.white, size: 30),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatsSection() {
    return Obx(() {
      final stats = controller.dashboardStats.value;

      return Row(
        children: [
          Expanded(
            child: DashboardCard(
              title: 'ECG Records',
              value: stats?.ecgRecords.total.toString() ?? '0',
              subtitle:
                  '${stats?.ecgRecords.pendingReview ?? 0} pending review',
              icon: Icons.favorite_outline,
              color: AppColors.heartRate,
              onTap: controller.navigateToECGHistory,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: DashboardCard(
              title: 'Consultations',
              value: stats?.consultations.doctorsConsulted.toString() ?? '0',
              subtitle: 'Doctors consulted',
              icon: Icons.medical_services_outlined,
              color: AppColors.doctor,
              onTap: controller.navigateToConsultations,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'Upload ECG',
                subtitle: 'Get AI analysis',
                icon: Icons.add_a_photo,
                color: AppColors.heartRate,
                onTap: controller.navigateToECGUpload,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                title: 'Find Doctors',
                subtitle: 'Consult specialists',
                icon: Icons.search,
                color: AppColors.doctor,
                onTap: controller.navigateToFindDoctors,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'View Reports',
                subtitle: 'Download reports',
                icon: Icons.description,
                color: AppColors.info,
                onTap: controller.navigateToReports,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                title: 'Emergency',
                subtitle: 'Get help now',
                icon: Icons.emergency,
                color: AppColors.error,
                onTap: controller.showEmergencyOptions,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'Submit Complaint',
                subtitle: 'Report an issue',
                icon: Icons.report_problem_outlined,
                color: AppColors.warning,
                onTap: controller.navigateToSubmitComplaint,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                title: 'Provide Feedback',
                subtitle: 'Rate your experience',
                icon: Icons.star_outline,
                color: AppColors.success,
                onTap: controller.navigateToProvideFeedback,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentActivitySection() {
    return Obx(() {
      final recentActivities = controller.recentActivities;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: controller.navigateToECGHistory,
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (recentActivities.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.history, size: 64, color: AppColors.textLight),
                    SizedBox(height: 16),
                    Text(
                      'No recent activity',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Upload your first ECG to get started',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentActivities.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final activity = recentActivities[index];
                return RecentActivityCard(
                  ecgRecord: activity,
                  onTap: () => controller.navigateToECGDetails(activity.id),
                );
              },
            ),
        ],
      );
    });
  }
}
