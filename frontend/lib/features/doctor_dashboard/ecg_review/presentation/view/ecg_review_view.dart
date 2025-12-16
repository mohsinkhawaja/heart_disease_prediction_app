import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/features/doctor_dashboard/ecg_review/presentation/viewmodels/ecg_review_viewmodel.dart';
import 'package:get/get.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:frontend/core/models/ecg_record.dart';
import 'package:frontend/core/services/api_service.dart';

class EcgReviewView extends GetView<ECGReviewViewModel> {
  const EcgReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(
        title: 'Review ECG',
        backgroundColor: AppColors.background,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child:
              controller.ecgRecord.value == null
                  ? const Center(child: Text('Loading report...'))
                  : _buildReviewContent(),
        ),
      ),
    );
  }

  Widget _buildReviewContent() {
    final record = controller.ecgRecord.value!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Patient and report info
            _buildPatientInfoSection(record),
            const SizedBox(height: 24),

            // ECG Image
            _buildEcgImageSection(record),
            const SizedBox(height: 24),

            // AI Analysis
            _buildAIAnalysisSection(record),
            const SizedBox(height: 24),

            // Doctor's Diagnosis and Comments
            _buildDiagnosisSection(),
            const SizedBox(height: 24),

            // Action buttons
            _buildActionButtons(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientInfoSection(ECGRecord record) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient ID: ${record.patientId}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Uploaded: ${record.uploadTimestamp}'),
            Text('Status: ${record.reportStatus}'),
          ],
        ),
      ),
    );
  }

  Widget _buildEcgImageSection(ECGRecord record) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ECG Image',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 4 / 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildEcgImage(record),
          ),
        ),
      ],
    );
  }

  Widget _buildEcgImage(ECGRecord record) {
    final path = record.filePath;
    if (path.isEmpty) {
      return Container(
        color: Colors.grey[200],
        child: const Center(child: Text('No image')),
      );
    }
    final full = path.startsWith('http') ? path : '${ApiService.baseUrl}$path';
    return Image.network(
      full,
      fit: BoxFit.cover,
      errorBuilder:
          (_, __, ___) => Container(
            color: Colors.grey[200],
            child: const Center(child: Text('Image unavailable')),
          ),
      loadingBuilder: (c, w, progress) {
        if (progress == null) return w;
        return Center(
          child: CircularProgressIndicator(
            value:
                progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded /
                        progress.expectedTotalBytes!
                    : null,
          ),
        );
      },
    );
  }

  Widget _buildAIAnalysisSection(ECGRecord record) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Preliminary Analysis',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 12),
            Text('Prediction: ${record.aiPrediction ?? 'N/A'}'),
            Text(
              'Confidence: ${record.confidenceScore?.toStringAsFixed(2) ?? 'N/A'}%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Doctor\'s Diagnosis',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: controller.diagnosisController,
          label: 'Diagnosis',
          hint: 'Your official diagnosis',
          maxLines: 4,
          validator: (value) => value!.isEmpty ? 'Diagnosis is required' : null,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: controller.commentsController,
          label: 'Comments & Recommendations (Optional)',
          hint: 'Add detailed comments for the patient',
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: controller.navigateToPrescription,
            icon: const Icon(Icons.add_box_outlined),
            label: const Text('Add Prescription'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: controller.submitReview,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Finalize Review'),
          ),
        ),
      ],
    );
  }
}
