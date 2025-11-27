import 'package:flutter/material.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/ecg_analysis/presentation/viewmodels/ecg_analysis_viewmodel.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';

class ECGResultsView extends GetView<ECGAnalysisViewModel> {
  const ECGResultsView({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    int? recordId;

    if (args is int) {
      recordId = args;
    } else if (args is Map) {
      recordId = args['recordId'];
      // If we have the full result, we might want to use it directly
      // but for now let's just ensure we get the ID to load the record
    }

    // Check if the recordId is available and load the record
    if (recordId != null && controller.analysisResult.value?.id != recordId) {
      controller.loadECGRecord(recordId);
    }

    return Scaffold(
      appBar: CustomAppBar.patient(
        title: 'ECG Results',
        actions: [
          Obx(
            () => IconButton(
              icon: const Icon(Icons.download),
              onPressed:
                  controller.analysisResult.value != null
                      ? controller.downloadReport
                      : null,
            ),
          ),
          Obx(
            () => IconButton(
              icon: const Icon(Icons.share),
              onPressed:
                  controller.analysisResult.value != null
                      ? controller.shareResults
                      : null,
            ),
          ),
        ],
        backgroundColor: AppColors.background,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child:
              controller.analysisResult.value != null
                  ? _buildResultsContent()
                  : _buildLoadingState(),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading ECG results...'),
        ],
      ),
    );
  }

  Widget _buildResultsContent() {
    final result = controller.analysisResult.value!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPatientDetailsSection(),

          const SizedBox(height: 24),

          _buildStatusHeader(result),

          const SizedBox(height: 24),

          _buildECGImageSection(result),

          const SizedBox(height: 24),

          _buildAIAnalysisSection(result),

          const SizedBox(height: 24),

          if (result.isReviewed) _buildDoctorReviewSection(result),

          const SizedBox(height: 24),

          _buildRecommendationsSection(result),

          const SizedBox(height: 24),

          _buildFileInfoSection(result),

          const SizedBox(height: 24),

          _buildActionButtons(),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPatientDetailsSection() {
    final authService = Get.find<AuthService>();
    final user = authService.currentUser;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: AppColors.primary, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Patient Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildAnalysisItem(
              'Name',
              user?.fullName ?? 'Unknown',
              Icons.person_outline,
            ),
            _buildAnalysisItem(
              'Email',
              user?.email ?? 'Unknown',
              Icons.email_outlined,
            ),
            // Add more details if available in User model or overrides
          ],
        ),
      ),
    );
  }

  Widget _buildECGImageSection(dynamic result) {
    // Construct full image URL if it's a relative path
    // Note: You might need to adjust the base URL logic depending on your API setup
    String imagePath = result.filePath;
    // Normalize path separators for Windows compatibility
    imagePath = imagePath.replaceAll('\\', '/');

    // Remove 'ecg_images/' prefix if present to map to /static/ endpoint
    if (imagePath.contains('ecg_images/')) {
      imagePath = imagePath.split('ecg_images/').last;
    }

    final imageUrl =
        result.filePath.startsWith('http')
            ? result.filePath
            : '${ApiService.baseUrl}/static/$imagePath';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.image, color: AppColors.info, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'ECG Image',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                imageUrl,
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 8),
                          Text('Could not load ECG image'),
                        ],
                      ),
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 200,
                    color: Colors.grey[100],
                    child: Center(
                      child: CircularProgressIndicator(
                        value:
                            loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(dynamic result) {
    final isAbnormal =
        result.aiPrediction?.toLowerCase().contains('abnormal') ?? false;
    final requiresAttention = result.requiresImmediateAttention ?? false;

    Color statusColor = AppColors.success;
    IconData statusIcon = Icons.check_circle;
    String statusText = 'Normal';

    if (requiresAttention) {
      statusColor = AppColors.error;
      statusIcon = Icons.warning;
      statusText = 'Requires Immediate Attention';
    } else if (isAbnormal) {
      statusColor = AppColors.warning;
      statusIcon = Icons.info;
      statusText = 'Abnormal Pattern Detected';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 2),
      ),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  result.isReviewed
                      ? 'Reviewed by doctor'
                      : 'AI analysis completed',
                  style: TextStyle(
                    fontSize: 14,
                    color: statusColor.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIAnalysisSection(dynamic result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.psychology, color: AppColors.info, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'AI Analysis',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildAnalysisItem(
              'Primary Prediction',
              result.aiPrediction ?? 'No prediction available',
              Icons.analytics,
            ),
            if (result.confidenceScore != null)
              _buildAnalysisItem(
                'Confidence Score',
                '${(result.confidenceScore * 100).toStringAsFixed(1)}%',
                Icons.percent,
              ),
            if (result.processingTime != null)
              _buildAnalysisItem(
                'Processing Time',
                '${result.processingTime.toStringAsFixed(2)} seconds',
                Icons.timer,
              ),
            if (result.analysisDetails != null)
              _buildDetailedAnalysis(result.analysisDetails),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedAnalysis(Map<String, dynamic> details) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const Text(
          'Detailed Analysis',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (details['top_predictions'] != null)
          _buildTopPredictions(details['top_predictions']),
        if (details['image_quality'] != null)
          _buildImageQuality(details['image_quality']),
      ],
    );
  }

  Widget _buildTopPredictions(List predictions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Alternative Predictions:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        ...predictions
            .take(3)
            .map(
              (pred) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      pred['condition'] ?? 'Unknown',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${(pred['probability'] * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildImageQuality(Map<String, dynamic> quality) {
    final score = quality['quality_score'] ?? 0;
    final isGood = quality['is_good_quality'] ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Image Quality Score:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:
                    isGood
                        ? AppColors.success.withValues(alpha: 0.1)
                        : AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${score.toStringAsFixed(0)}/100',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isGood ? AppColors.success : AppColors.warning,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoctorReviewSection(dynamic result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.medical_services, color: AppColors.doctor, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Doctor Review',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (result.doctorDiagnosis != null)
              _buildAnalysisItem(
                'Diagnosis',
                result.doctorDiagnosis,
                Icons.medical_information,
              ),
            if (result.doctorComments != null)
              _buildAnalysisItem(
                'Doctor Comments',
                result.doctorComments,
                Icons.comment,
              ),
            if (result.doctorRecommendations != null)
              _buildAnalysisItem(
                'Recommendations',
                result.doctorRecommendations,
                Icons.recommend,
              ),
            if (result.reviewTimestamp != null)
              _buildAnalysisItem(
                'Reviewed On',
                _formatDateTime(result.reviewTimestamp),
                Icons.schedule,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection(dynamic result) {
    List<String> recommendations = [];

    if (result.analysisDetails?['recommendations'] != null) {
      recommendations.addAll(
        List<String>.from(result.analysisDetails['recommendations']),
      );
    }

    if (result.doctorRecommendations != null) {
      recommendations.add(result.doctorRecommendations);
    }

    if (recommendations.isEmpty) {
      recommendations = [
        'Follow up with your healthcare provider',
        'Maintain a healthy lifestyle',
        'Monitor your symptoms',
      ];
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: AppColors.warning,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Recommendations',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...recommendations.map(
              (rec) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.success,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rec,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileInfoSection(dynamic result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'File Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildAnalysisItem(
              'File Name',
              result.originalFilename ?? 'Unknown',
              Icons.insert_drive_file,
            ),
            _buildAnalysisItem(
              'Upload Date',
              _formatDateTime(result.createdAt),
              Icons.calendar_today,
            ),
            if (result.fileSize != null)
              _buildAnalysisItem(
                'File Size',
                _formatFileSize(result.fileSize),
                Icons.storage,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: controller.downloadReport,
          icon: const Icon(Icons.download),
          label: const Text('Download Report'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: controller.shareResults,
          icon: const Icon(Icons.share),
          label: const Text('Share Results'),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: controller.consultDoctor,
          icon: const Icon(Icons.medical_services),
          label: const Text('Consult Doctor'),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.doctor),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }

  String _formatDateTime(dynamic dateTime) {
    if (dateTime == null) return 'Unknown';

    DateTime dt;
    if (dateTime is String) {
      dt = DateTime.parse(dateTime);
    } else if (dateTime is DateTime) {
      dt = dateTime;
    } else {
      return 'Unknown';
    }

    return '${dt.day}/${dt.month}/${dt.year} at ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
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
}
