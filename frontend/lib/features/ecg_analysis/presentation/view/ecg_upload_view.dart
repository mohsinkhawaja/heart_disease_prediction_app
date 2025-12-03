import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:frontend/features/ecg_analysis/presentation/viewmodels/ecg_analysis_viewmodel.dart';
import 'package:get/get.dart';

class ECGUploadView extends GetView<ECGAnalysisViewModel> {
  const ECGUploadView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.patient(
        title: 'Upload ECG',
        backgroundColor: AppColors.patient,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          message: controller.loadingMessage.value,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Instructions Card
                  _buildInstructionsCard(),

                  const SizedBox(height: 24),

                  // File Upload Section
                  _buildFileUploadSection(),

                  const SizedBox(height: 24),

                  // Patient Information Section
                  _buildPatientInfoSection(),

                  const SizedBox(height: 32),

                  // Upload Button
                  _buildUploadButton(),

                  const SizedBox(height: 16),

                  // Disclaimer
                  _buildDisclaimer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionsCard() {
    return Card(
      color: AppColors.info.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.info, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'ECG Upload Guidelines',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInstructionItem('📱 Take a clear photo of your ECG report'),
            _buildInstructionItem(
              '💡 Ensure good lighting and minimal shadows',
            ),
            _buildInstructionItem(
              '📏 Include the entire ECG trace in the frame',
            ),
            _buildInstructionItem(
              '🔍 Make sure text and lines are clearly visible',
            ),
            _buildInstructionItem('📄 Supported formats: JPG, PNG, PDF'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.warning,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Only upload actual ECG images. Other images (photos, documents, etc.) will be rejected.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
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

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.textSecondary,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildFileUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select ECG File',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Obx(() => _buildFileUploadCard()),
      ],
    );
  }

  Widget _buildFileUploadCard() {
    final selectedFile = controller.selectedFile.value;
    return Card(
      child: InkWell(
        onTap: controller.selectFile,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  selectedFile != null ? AppColors.success : AppColors.border,
              width: 2,
              style: BorderStyle.solid,
            ),
          ),
          child:
              selectedFile != null
                  ? _buildSelectedFileWidget(selectedFile)
                  : _buildFileUploadPrompt(),
        ),
      ),
    );
  }

  Widget _buildFileUploadPrompt() {
    return Column(
      children: [
        const Icon(
          Icons.cloud_upload_outlined,
          size: 64,
          color: AppColors.textSecondary,
        ),
        const SizedBox(height: 16),
        const Text(
          'Tap to select ECG file',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Choose from camera or gallery',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildUploadOption(
              icon: Icons.camera_alt,
              label: 'Camera',
              onTap: () => controller.takePhoto(),
            ),
            _buildUploadOption(
              icon: Icons.photo_library,
              label: 'Gallery',
              onTap: () => controller.selectFromGallery(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUploadOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedFileWidget(dynamic file) {
    final fileName =
        controller.selectedFile.value?.path.split('/').last ?? 'Unknown';
    // File size will be shown as "N/A" on web since we can't get it synchronously
    final fileSize = 0; // Placeholder, actual size not available on web

    return Column(
      children: [
        const Icon(Icons.check_circle, size: 48, color: AppColors.success),
        const SizedBox(height: 16),
        const Text(
          'File Selected',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.success,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(_getFileIcon(fileName), color: AppColors.info, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      fileSize > 0 ? _formatFileSize(fileSize) : 'Size: N/A',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: controller.removeFile,
                icon: const Icon(Icons.close, color: AppColors.error),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  Widget _buildPatientInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Additional Information (Optional)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Symptoms',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => DropdownButtonFormField<String>(
            initialValue:
                controller.selectedSymptom.value.isEmpty
                    ? null
                    : controller.selectedSymptom.value,
            items:
                controller.symptomOptions
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
            onChanged: (v) => controller.selectedSymptom.value = v ?? '',
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.health_and_safety_outlined),
              border: OutlineInputBorder(),
              hintText: 'Select a symptom',
            ),
          ),
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: controller.notesController,
          label: 'Patient Notes',
          hint: 'Any additional notes or concerns',
          prefixIcon: Icons.note_outlined,
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        _buildPrioritySelector(),
      ],
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Priority Level',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => DropdownButtonFormField<String>(
            initialValue: controller.selectedPriority.value,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.priority_high_outlined),
              border: OutlineInputBorder(),
            ),
            items:
                controller.priorityOptions.map<DropdownMenuItem<String>>((
                  priority,
                ) {
                  return DropdownMenuItem<String>(
                    value: priority['value'] as String,
                    child: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          color: priority['color'] as Color,
                          size: 12,
                        ),
                        const SizedBox(width: 8),
                        Text(priority['label'] as String),
                      ],
                    ),
                  );
                }).toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectedPriority.value = value;
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUploadButton() {
    return Obx(
      () => ElevatedButton.icon(
        onPressed:
            controller.selectedFile.value != null && !controller.isLoading.value
                ? controller.uploadAndAnalyze
                : null,
        icon:
            controller.isLoading.value
                ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                : const Icon(Icons.upload),
        label: Text(
          controller.isLoading.value ? 'Processing...' : 'Upload & Analyze',
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.heartRate,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_outlined, color: AppColors.warning, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Important Disclaimer',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'This AI analysis is for screening purposes only and should not replace professional medical advice. Always consult with a qualified healthcare provider for proper diagnosis and treatment.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
