import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared_widgets/custom_appbar.dart';
import '../../../../core/shared_widgets/loading_overlay.dart';
import '../services/doctor_document_service.dart';
import '../widgets/document_card.dart';
import '../widgets/upload_instructions_card.dart';

class DoctorDocumentView extends StatelessWidget {
  const DoctorDocumentView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DoctorDocumentService());

    return Scaffold(
      appBar: CustomAppBar.doctor(
        title: 'Credential Documents',
        backgroundColor: AppColors.background,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.fetchDocuments,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Verification Status Card
                  _buildVerificationStatusCard(controller),
                  const SizedBox(height: 16),

                  // Upload Instructions
                  const UploadInstructionsCard(),
                  const SizedBox(height: 16),

                  // Upload Button
                  _buildUploadButton(controller),
                  const SizedBox(height: 24),

                  // Documents List
                  _buildDocumentsList(controller),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationStatusCard(DoctorDocumentService controller) {
    final status = controller.overallVerificationStatus;
    Color statusColor;
    IconData statusIcon;

    if (controller.hasApprovedDocuments) {
      statusColor = AppColors.success;
      statusIcon = Icons.verified;
    } else if (controller.hasPendingDocuments) {
      statusColor = AppColors.warning;
      statusIcon = Icons.pending;
    } else if (controller.hasRejectedDocuments) {
      statusColor = AppColors.error;
      statusIcon = Icons.cancel;
    } else {
      statusColor = AppColors.textSecondary;
      statusIcon = Icons.upload_file;
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(statusIcon, color: statusColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Verification Status',
                    style: Theme.of(Get.context!).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadButton(DoctorDocumentService controller) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed:
            controller.isUploading.value ? null : controller.uploadDocument,
        icon:
            controller.isUploading.value
                ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                : const Icon(Icons.upload_file),
        label: Text(
          controller.isUploading.value ? 'Uploading...' : 'Upload Document',
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildDocumentsList(DoctorDocumentService controller) {
    if (controller.documents.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Uploaded Documents (${controller.documents.length})',
          style: Theme.of(
            Get.context!,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.documents.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final document = controller.documents[index];
            return DocumentCard(
              document: document,
              onDelete: () => controller.deleteDocument(document.id),
              onDownload: () => controller.downloadDocument(document),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(
            Icons.description_outlined,
            size: 80,
            color: AppColors.textLight,
          ),
          const SizedBox(height: 16),
          Text(
            'No Documents Uploaded',
            style: Theme.of(Get.context!).textTheme.headlineSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload your medical credentials to get verified',
            style: Theme.of(
              Get.context!,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textLight),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
