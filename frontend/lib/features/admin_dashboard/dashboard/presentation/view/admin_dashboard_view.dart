import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/features/admin_dashboard/widgets/admin_quick_action_card.dart';
import 'package:frontend/features/admin_dashboard/widgets/admin_recent_activity_card.dart';
import 'package:frontend/features/admin_dashboard/widgets/admin_stat_card.dart';
import 'package:get/get.dart';
import '../viewmodel/admin_dashboard_viewmodel.dart';

class AdminDashboardView extends GetView<AdminDashboardViewModel> {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar.admin(
        title: AppStrings.dashboard,
        actions: [
          IconButton(
            onPressed: controller.showNotifications,
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined, color: Colors.white),
                Obx(
                  () =>
                      controller.hasNotifications.value
                          ? Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 12,
                                minHeight: 12,
                              ),
                            ),
                          )
                          : const SizedBox(),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: controller.handleMenuAction,
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(Icons.settings, color: AppColors.textPrimary),
                        SizedBox(width: 8),
                        Text('System Settings'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'backup',
                    child: Row(
                      children: [
                        Icon(Icons.backup, color: AppColors.textPrimary),
                        SizedBox(width: 8),
                        Text('Data Backup'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'reports',
                    child: Row(
                      children: [
                        Icon(Icons.analytics, color: AppColors.textPrimary),
                        SizedBox(width: 8),
                        Text('System Reports'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
            icon: const Icon(Icons.more_vert, color: Colors.white),
          ),
        ],
      ),
      body: Obx(
        () =>
            controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                  onRefresh: controller.refreshDashboard,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWelcomeSection(),
                        const SizedBox(height: 20),
                        _buildSystemStatsSection(),
                        const SizedBox(height: 20),
                        _buildQuickActionsSection(),
                        const SizedBox(height: 20),
                        _buildPendingActionsSection(),
                        const SizedBox(height: 20),
                        _buildRecentActivitySection(),
                        const SizedBox(height: 20),
                        _buildSystemHealthSection(),
                      ],
                    ),
                  ),
                ),
      ),
      bottomNavigationBar: Obx(() => _buildBottomNavigation()),
    );
  }

  Widget _buildWelcomeSection() {
    return Obx(() {
      final user = controller.currentUser.value;
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.indigo[600]!, Colors.indigo[800]!],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.indigo.withValues(alpha: 0.3),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, ${user?.fullName ?? 'Admin'}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'System Administrator',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Last login: ${user?.lastLogin?.toLocal().toString().split('.')[0] ?? 'N/A'}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSystemStatsSection() {
    return Obx(() {
      final stats = controller.dashboardStats.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: [
              AdminStatCard(
                title: 'Total Patients',
                value: stats?.users.patients.toString() ?? '0',
                icon: Icons.people,
                color: AppColors.patient,
                trend: '',
                onTap: () => controller.navigateToUserManagement(),
              ),
              AdminStatCard(
                title: 'Total Doctors',
                value: stats?.users.doctors.toString() ?? '0',
                icon: Icons.medical_services,
                color: AppColors.doctor,
                trend: '',
                onTap: () => controller.navigateToDoctorManagement(),
              ),
              AdminStatCard(
                title: 'Pending Approvals',
                value: stats?.users.pendingDoctors.toString() ?? '0',
                icon: Icons.pending_actions,
                color: AppColors.warning,
                trend: '',
                onTap: () => controller.navigateToPendingApprovals(),
              ),
              AdminStatCard(
                title: 'Total Reports',
                value: stats?.ecgRecords.total.toString() ?? '0',
                icon: Icons.assignment,
                color: AppColors.info,
                trend: '',
                onTap: () => controller.navigateToReportsManagement(),
              ),
            ],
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
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.0,
          children: [
            AdminQuickActionCard(
              title: 'Approve Doctors',
              icon: Icons.how_to_reg,
              color: AppColors.success,
              onTap: () => controller.navigateToDoctorApprovals(),
            ),
            AdminQuickActionCard(
              title: 'Manage Users',
              icon: Icons.people_alt,
              color: AppColors.patient,
              onTap: () => controller.navigateToUserManagement(),
            ),
            AdminQuickActionCard(
              title: 'View Complaints',
              icon: Icons.feedback,
              color: AppColors.error,
              onTap: () => controller.navigateToComplaints(),
            ),
            AdminQuickActionCard(
              title: 'System Reports',
              icon: Icons.analytics,
              color: AppColors.info,
              onTap: () => controller.navigateToSystemReports(),
            ),
            AdminQuickActionCard(
              title: 'Backup Data',
              icon: Icons.backup,
              color: AppColors.doctor,
              onTap: () => controller.initiateBackup(),
            ),
            AdminQuickActionCard(
              title: 'Settings',
              icon: Icons.settings,
              color: AppColors.grey,
              onTap: () => controller.navigateToSettings(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPendingActionsSection() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pending Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Obx(
                () =>
                    controller.pendingActions.isNotEmpty
                        ? TextButton(
                          onPressed: () => controller.viewAllPendingActions(),
                          child: const Text('View All'),
                        )
                        : const SizedBox(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  spreadRadius: 1,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child:
                controller.pendingActions.isEmpty
                    ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 48,
                              color: AppColors.textLight,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'No pending actions',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount:
                          controller.pendingActions.length > 5
                              ? 5
                              : controller.pendingActions.length,
                      separatorBuilder:
                          (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final action = controller.pendingActions[index];
                        return AdminRecentActivityCard(
                          title: action['title'],
                          subtitle: action['description'],
                          time: action['time'] ?? 'N/A',
                          icon: action['icon'],
                          color: action['color'],
                          onTap: () => controller.handlePendingAction(action),
                        );
                      },
                    ),
          ),
        ],
      );
    });
  }

  Widget _buildRecentActivitySection() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              TextButton(
                onPressed: () => controller.viewAllActivities(),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          controller.recentActivities.isEmpty
              ? Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      spreadRadius: 1,
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'No recent activity',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),
              )
              : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount:
                    controller.recentActivities.length > 5
                        ? 5
                        : controller.recentActivities.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final activity = controller.recentActivities[index];
                  return AdminRecentActivityCard(
                    title: activity['title'],
                    subtitle: activity['subtitle'],
                    time: activity['time'],
                    icon: activity['icon'],
                    color: activity['color'],
                    onTap: () => controller.handleActivityTap(activity),
                  );
                },
              ),
        ],
      );
    });
  }

  Widget _buildSystemHealthSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'System Health',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                spreadRadius: 1,
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildHealthItem(
                'Server Status',
                'Online',
                Colors.green,
                Icons.cloud_done,
              ),
              const Divider(),
              _buildHealthItem(
                'Database',
                'Healthy',
                Colors.green,
                Icons.storage,
              ),
              const Divider(),
              _buildHealthItem(
                'ML Service',
                'Running',
                Colors.green,
                Icons.psychology,
              ),
              const Divider(),
              _buildHealthItem(
                'Backup Status',
                'Last: 2 hours ago',
                Colors.blue,
                Icons.backup,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHealthItem(
    String title,
    String status,
    Color color,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            status,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: controller.currentIndex.value,
      onTap: controller.onTabChanged,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.indigo[600],
      unselectedItemColor: Colors.grey[600],
      backgroundColor: Colors.white,
      elevation: 8,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
        BottomNavigationBarItem(
          icon: Icon(Icons.medical_services),
          label: 'Doctors',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Reports'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ],
    );
  }
}
