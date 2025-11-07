import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/patient_dashboard/consultation_history/presentation/viewmodels/consultation_history_viewmodel.dart';
import 'package:get/get.dart';
import 'package:frontend/features/patient_dashboard/widgets/recent_activity_card.dart';

class ConsultationHistoryView extends GetView<ConsultationHistoryViewModel> {
  const ConsultationHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.patient(
        title: AppStrings.consultationHistory,
        backgroundColor: AppColors.patient,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.fetchConsultationHistory,
            child:
                controller.historyList.isEmpty
                    ? _buildEmptyState()
                    : _buildHistoryList(),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    return ListView.builder(
      itemCount: controller.historyList.length,
      itemBuilder: (context, index) {
        final record = controller.historyList[index];
        return RecentActivityCard(
          ecgRecord: record,
          onTap: () => controller.navigateToReportDetails(record.id),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: AppColors.textLight),
          SizedBox(height: 16),
          Text(
            'No consultation history found',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Upload your first ECG to get started.',
            style: TextStyle(fontSize: 14, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}
