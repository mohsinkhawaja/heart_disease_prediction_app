import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/admin_dashboard/user_management/presentation/viewmodels/user_management_viewmodel.dart';
import 'package:get/get.dart';

class UserManagementView extends GetView<UserManagementViewModel> {
  const UserManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.admin(
        title: AppStrings.userManagement,
        actions: [
          IconButton(
            onPressed: () => controller.fetchUsers(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.fetchUsers,
            child:
                controller.userList.isEmpty
                    ? _buildEmptyState()
                    : _buildUserList(),
          ),
        ),
      ),
    );
  }

  Widget _buildUserList() {
    return ListView.builder(
      itemCount: controller.userList.length,
      itemBuilder: (context, index) {
        final user = controller.userList[index];
        return UserManagementCard(
          user: user,
          onActivate: () => controller.activateUser(user.id),
          onDeactivate: () => controller.deactivateUser(user.id),
          onDelete: () => controller.deleteUser(user.id),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_alt_outlined, size: 80, color: AppColors.textLight),
          SizedBox(height: 16),
          Text(
            'No users found',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// You will also need to create this widget
class UserManagementCard extends StatelessWidget {
  final User user;
  final VoidCallback? onActivate;
  final VoidCallback? onDeactivate;
  final VoidCallback? onDelete;

  const UserManagementCard({
    super.key,
    required this.user,
    this.onActivate,
    this.onDeactivate,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = user.isActive ? AppColors.success : AppColors.error;
    final statusText = user.isActive ? 'Active' : 'Inactive';
    final actionIcon =
        user.isActive ? Icons.lock_open_outlined : Icons.lock_outlined;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.patient.withValues(alpha: 0.1),
          child: Text(
            user.initials,
            style: const TextStyle(color: AppColors.patient),
          ),
        ),
        title: Text(
          user.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(user.email),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: TextStyle(color: statusColor, fontSize: 12),
              ),
            ),
            if (user.userType != 'admin') ...[
              IconButton(
                icon: Icon(actionIcon, color: AppColors.textSecondary),
                onPressed: user.isActive ? onDeactivate : onActivate,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: onDelete,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
