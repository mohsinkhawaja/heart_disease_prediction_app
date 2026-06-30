import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/bottom_navigation_bar.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/doctor_dashboard/dashboard/presentation/viewmodels/doctor_dashboard_viewmodel.dart';
import 'package:frontend/features/patient_dashboard/widgets/dashboard_card.dart';
import 'package:frontend/features/patient_dashboard/widgets/recent_activity_card.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';

class DoctorDashboardView extends GetView<DoctorDashboardViewModel> {
  const DoctorDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(
        title: AppStrings.doctor,
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.notifications),
            icon: const Icon(Icons.notifications_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => controller.showLogoutDialog(),
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: AppColors.error),
                        SizedBox(width: 8),
                        Text(AppStrings.logout),
                      ],
                    ),
                  ),
                ],
          ),
        ],
        backgroundColor: AppColors.background,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.refreshDashboard,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeSection(),
                  const SizedBox(height: 24),
                  _buildStatsSection(),
                  const SizedBox(height: 24),
                  _buildUrgentCasesSection(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => CustomBottomNavigationBar.doctor(
          currentIndex: controller.currentIndex.value,
          onTap: controller.onTabChanged,
        ),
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
            colors: [AppColors.doctor, AppColors.successLight],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello,',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              user?.fullName ?? 'Doctor',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your expertise is vital. Ready to review?',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatsSection() {
    return Obx(() {
      return Row(
        children: [
          Expanded(
            child: DashboardCard(
              title: 'Patients',
              value: controller.totalPatients.value.toString(),
              icon: Icons.people_outline,
              color: AppColors.patient,
              onTap:
                  () => controller.onTabChanged(1), // Navigate to patients list
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: DashboardCard(
              title: 'Pending Reviews',
              value: controller.pendingReviews.value.toString(),
              icon: Icons.pending_actions,
              color: AppColors.warning,
              onTap:
                  () =>
                      controller.onTabChanged(2), // Navigate to pending reviews
            ),
          ),
        ],
      );
    });
  }

  Widget _buildUrgentCasesSection() {
    return Obx(() {
      final urgentCases = controller.urgentCases;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Urgent Cases',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              if (urgentCases.isNotEmpty)
                TextButton(
                  onPressed: () => controller.onTabChanged(2),
                  child: const Text('View All'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (urgentCases.isEmpty)
            const Center(child: Text('No urgent cases to review.')),
          ...urgentCases
              .take(3)
              .map(
                (record) => RecentActivityCard(
                  ecgRecord: record,
                  onTap: () => controller.navigateToReview(record.id),
                ),
              ),
        ],
      );
    });
  }
}
