import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/models/feedback.dart' as models;
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/admin_dashboard/feedback_management/presentation/viewmodels/feedback_management_viewmodel.dart';
import 'package:get/get.dart';

class FeedbackManagementView extends GetView<FeedbackManagementViewModel> {
  const FeedbackManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.admin(title: AppStrings.feedbackManagement),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.fetchFeedback,
            child:
                controller.feedbackList.isEmpty
                    ? _buildEmptyState()
                    : _buildFeedbackList(),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackList() {
    return ListView.builder(
      itemCount: controller.feedbackList.length,
      itemBuilder: (context, index) {
        final feedback = controller.feedbackList[index];
        return FeedbackCard(
          feedback: feedback,
          onApprove: () => controller.moderateFeedback(feedback.id, true),
          onReject: () => controller.moderateFeedback(feedback.id, false),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.rate_review_outlined,
            size: 80,
            color: AppColors.textLight,
          ),
          SizedBox(height: 16),
          Text(
            'No feedback to moderate',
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

// A new widget for displaying feedback cards
class FeedbackCard extends StatelessWidget {
  final models.Feedback feedback;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const FeedbackCard({
    super.key,
    required this.feedback,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    // final statusColor =
    //     feedback.isApproved ? AppColors.success : AppColors.error;
    // final statusText = feedback.isApproved ? 'Approved' : 'Rejected';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(
          feedback.title ?? 'No title',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(feedback.reviewText ?? ''),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!feedback.isApproved)
              ElevatedButton(
                onPressed: onApprove,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                ),
                child: const Text('Approve'),
              ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onReject,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              child: Text(feedback.isApproved ? 'Reject' : 'Remove'),
            ),
          ],
        ),
      ),
    );
  }
}
