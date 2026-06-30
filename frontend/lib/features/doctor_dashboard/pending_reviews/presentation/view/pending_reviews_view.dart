import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_fonts.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import '../viewmodels/pending_reviews_viewmodel.dart';

class PendingReviewsView extends GetView<PendingReviewsViewModel> {
  const PendingReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar.doctor(
        title: 'Pending Reviews',
        backgroundColor: AppColors.background,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error.value.isNotEmpty) {
          return _buildError();
        }
        if (controller.pendingRecords.isEmpty) {
          return _buildEmpty();
        }
        return RefreshIndicator(
          onRefresh: controller.loadPendingReviews,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.pendingRecords.length,
            itemBuilder: (context, index) =>
                _buildRecordCard(controller.pendingRecords[index]),
          ),
        );
      }),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              'Could not load pending reviews',
              style: AppFonts.bodyLarge.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: controller.loadPendingReviews,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.doctor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 72,
            color: AppColors.success.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 16),
          Text(
            'All caught up!',
            style: AppFonts.headlineSmall.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'No ECG records are waiting for review.',
            style: AppFonts.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(Map<String, dynamic> record) {
    final priority = record['priority_level'] as String? ?? 'normal';
    final priorityColor = controller.priorityColor(priority);
    final patientName = record['patient_name'] ?? record['patient']?['full_name'] ?? 'Unknown Patient';
    final createdAt = record['created_at'] as String? ?? '';
    final formattedDate = createdAt.isNotEmpty
        ? createdAt.substring(0, createdAt.length >= 10 ? 10 : createdAt.length)
        : 'N/A';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => controller.openReview(record),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 64,
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patientName,
                      style: AppFonts.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Submitted: $formattedDate',
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        priority.toUpperCase(),
                        style: AppFonts.labelSmall.copyWith(
                          color: priorityColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.textLight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}