import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/models/complaint.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/admin_dashboard/complaint_management/presentation/viewmodels/complaint_management_viewmodel.dart';
import 'package:get/get.dart';

class ComplaintManagementView extends GetView<ComplaintManagementViewModel> {
  const ComplaintManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.admin(title: AppStrings.complaints),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.fetchComplaints,
            child:
                controller.complaints.isEmpty
                    ? _buildEmptyState()
                    : _buildComplaintList(),
          ),
        ),
      ),
    );
  }

  Widget _buildComplaintList() {
    return ListView.builder(
      itemCount: controller.complaints.length,
      itemBuilder: (context, index) {
        final complaint = controller.complaints[index];
        return ComplaintCard(
          complaint: complaint,
          onResolve: () => controller.resolveComplaint(complaint.id),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.feedback_outlined, size: 80, color: AppColors.textLight),
          SizedBox(height: 16),
          Text(
            'No complaints to manage',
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

// A new widget for displaying complaint cards
class ComplaintCard extends StatelessWidget {
  final Complaint complaint;
  final VoidCallback onResolve;

  const ComplaintCard({
    super.key,
    required this.complaint,
    required this.onResolve,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
        complaint.isResolved ? AppColors.success : AppColors.warning;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(
          complaint.subject,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(complaint.description),
        trailing:
            complaint.isResolved
                ? Icon(Icons.check_circle_outline, color: AppColors.success)
                : ElevatedButton(
                  onPressed: onResolve,
                  style: ElevatedButton.styleFrom(backgroundColor: statusColor),
                  child: const Text('Resolve'),
                ),
      ),
    );
  }
}
