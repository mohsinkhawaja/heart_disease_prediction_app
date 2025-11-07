import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import '../viewmodels/multi_modal_viewmodel.dart';

class MultiModalUploadView extends GetView<MultiModalViewModel> {
  const MultiModalUploadView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.patient(
        title: 'Multi-Modal Analysis',
        backgroundColor: AppColors.patient,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          message: controller.loadingMessage.value,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAnalysisTypeSelector(),
                const SizedBox(height: 24),
                _buildDynamicUploadSection(),
                const SizedBox(height: 24),
                _buildAdditionalInfoSection(),
                const SizedBox(height: 32),
                _buildAnalyzeButton(),
                const SizedBox(height: 16),
                _buildDisclaimer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisTypeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Analysis Type',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => Column(
                children: [
                  _buildAnalysisOption(
                    'ECG Image',
                    'Upload ECG image for visual analysis',
                    Icons.image,
                    'ecg_image',
                    controller.selectedAnalysisType.value == 'ecg_image',
                  ),
                  const SizedBox(height: 12),
                  _buildAnalysisOption(
                    'Arrhythmia Signal',
                    'Record or upload ECG signal data',
                    Icons.monitor_heart,
                    'arrhythmia',
                    controller.selectedAnalysisType.value == 'arrhythmia',
                  ),
                  const SizedBox(height: 12),
                  _buildAnalysisOption(
                    'Heart Sound',
                    'Record heart sounds for analysis',
                    Icons.hearing,
                    'heart_sound',
                    controller.selectedAnalysisType.value == 'heart_sound',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisOption(
    String title,
    String description,
    IconData icon,
    String type,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () => controller.selectAnalysisType(type),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          color:
              isSelected
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicUploadSection() {
    return Obx(() {
      switch (controller.selectedAnalysisType.value) {
        case 'ecg_image':
          return _buildImageUploadSection();
        case 'arrhythmia':
          return _buildSignalRecordingSection();
        case 'heart_sound':
          return _buildAudioRecordingSection();
        default:
          return const SizedBox();
      }
    });
  }

  Widget _buildImageUploadSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ECG Image Upload',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () =>
                  controller.selectedFile.value != null
                      ? _buildSelectedImagePreview()
                      : _buildImageUploadPrompt(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignalRecordingSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ECG Signal Recording',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.info.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Icon(Icons.monitor_heart, size: 48, color: AppColors.info),
                  const SizedBox(height: 12),
                  const Text(
                    'ECG Signal Data',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Upload CSV file with ECG signal data\n(187 data points expected)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () =>
                        controller.signalData.isNotEmpty
                            ? _buildSignalDataPreview()
                            : ElevatedButton.icon(
                              onPressed: controller.selectSignalFile,
                              icon: const Icon(Icons.upload_file),
                              label: const Text('Upload Signal File'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.info,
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

  Widget _buildAudioRecordingSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Heart Sound Recording',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Obx(
                    () => Icon(
                      controller.isRecording.value ? Icons.mic : Icons.hearing,
                      size: 48,
                      color:
                          controller.isRecording.value
                              ? AppColors.error
                              : AppColors.warning,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => Text(
                      controller.isRecording.value
                          ? 'Recording...'
                          : 'Heart Sound Recording',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color:
                            controller.isRecording.value
                                ? AppColors.error
                                : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => Text(
                      controller.isRecording.value
                          ? 'Duration: ${controller.recordingDuration.value.inSeconds}s'
                          : 'Record 10-30 seconds of heart sounds',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() => _buildAudioControls()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioControls() {
    if (controller.audioData.isNotEmpty) {
      return Column(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 32),
          const SizedBox(height: 8),
          const Text(
            'Audio Recorded Successfully',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Duration: ${(controller.audioData.length / 1000).toStringAsFixed(1)}s',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: controller.playRecording,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Play'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.info,
                ),
              ),
              ElevatedButton.icon(
                onPressed: controller.clearRecording,
                icon: const Icon(Icons.delete),
                label: const Text('Re-record'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
              ),
            ],
          ),
        ],
      );
    } else if (controller.isRecording.value) {
      return ElevatedButton.icon(
        onPressed: controller.stopRecording,
        icon: const Icon(Icons.stop),
        label: const Text('Stop Recording'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        ),
      );
    } else {
      return ElevatedButton.icon(
        onPressed: controller.startRecording,
        icon: const Icon(Icons.mic),
        label: const Text('Start Recording'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.warning,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        ),
      );
    }
  }

  Widget _buildSelectedImagePreview() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.success),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 24),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Image selected successfully',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: controller.removeFile,
            icon: const Icon(Icons.close, color: AppColors.error),
          ),
        ],
      ),
    );
  }

  Widget _buildSignalDataPreview() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.success),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 24),
          const SizedBox(height: 8),
          Text(
            'Signal Data Loaded',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${controller.signalData.length} data points',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: controller.clearSignalData,
            icon: const Icon(Icons.refresh),
            label: const Text('Load Different File'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadPrompt() {
    return InkWell(
      onTap: controller.selectFile,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border, style: BorderStyle.solid),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_upload_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Tap to select ECG image',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'JPG, PNG, or PDF format',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Additional Information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: controller.symptomsController,
              label: 'Symptoms',
              hint: 'Describe any symptoms',
              prefixIcon: Icons.health_and_safety_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: controller.notesController,
              label: 'Notes',
              hint: 'Additional notes or concerns',
              prefixIcon: Icons.note_outlined,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyzeButton() {
    return Obx(
      () => ElevatedButton.icon(
        onPressed:
            controller.canAnalyze() && !controller.isLoading.value
                ? controller.performAnalysis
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
                : const Icon(Icons.analytics),
        label: Text(
          controller.isLoading.value ? 'Analyzing...' : 'Analyze Now',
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
                'Medical Disclaimer',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'This AI analysis is for screening purposes only. Results should not replace professional medical consultation. Always consult healthcare providers for proper diagnosis and treatment.',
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
