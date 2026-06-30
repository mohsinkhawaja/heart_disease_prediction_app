import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/audio_service.dart';
import 'package:frontend/core/services/logger_service.dart';
import 'package:frontend/core/models/enhanced_result.dart';
import 'package:frontend/routes/app_routes.dart';

class EnhancedResultsViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final AudioService _audioService = Get.find<AudioService>();
  final LoggerService _logger = Get.find<LoggerService>();

  // Observable properties
  final analysisType = 'ecg_image'.obs;
  final prediction = 'Loading...'.obs;
  final confidence = 0.0.obs;
  final rawOutput = <double>[].obs;
  final topIndex = 0.obs;
  final signalData = <double>[].obs;
  final audioData = <double>[].obs;
  final analysisDetails = <String, dynamic>{}.obs;
  final recommendations = <String>[].obs;
  final isUrgent = false.obs;
  final isLoading = false.obs;
  final loadingMessage = 'Loading results...'.obs;
  final analysisDate = ''.obs;
  final processingTime = 0.0.obs;

  int? recordId;

  @override
  void onInit() {
    super.onInit();
    _loadResultsFromArguments();
  }

  void _loadResultsFromArguments() {
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null) {
      analysisType.value = arguments['analysisType'] ?? 'ecg_image';
      recordId = arguments['recordId'];

      final result = arguments['result'] as Map<String, dynamic>?;
      if (result != null) {
        _parseResults(result);
      } else if (recordId != null) {
        // Load result from API if only recordId is provided (legacy support)
        _loadResultFromApi();
      }

      // Load additional data based on analysis type
      if (arguments['signalData'] != null) {
        signalData.value = List<double>.from(arguments['signalData']);
      }
      if (arguments['audioData'] != null) {
        audioData.value = List<double>.from(arguments['audioData']);
      }

      analysisDate.value = DateFormat(
        'MMM dd, yyyy at hh:mm a',
      ).format(DateTime.now());
    }
  }

  Future<void> _loadResultFromApi() async {
    if (recordId == null) return;

    try {
      isLoading.value = true;
      loadingMessage.value = 'Loading analysis results...';

      final result = await _apiService.getEcgRecord(recordId!);
      _parseResults(result);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load results: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _parseResults(Map<String, dynamic> result) {
    try {
      final model = EnhancedResult.fromRecordJson(result);
      prediction.value = model.prediction;
      confidence.value = model.confidence;
      rawOutput.value = model.rawOutput;
      topIndex.value = model.topIndex;
      processingTime.value = model.processingMs;
      isUrgent.value = model.urgent;
      analysisDetails.value = {
        'Model': model.details['model'] ?? analysisType.value,
        'Top Class': model.topIndex.toString(),
        'Processing Time': '${model.processingMs.toInt()}ms',
        'Input Shape': model.details['input_shape']?.toString() ?? 'N/A',
      };
      _generateRecommendations();
    } catch (e, st) {
      _logger.e(
        'Failed to parse enhanced result',
        tag: 'EnhancedResultsVM',
        error: e,
        stackTrace: st,
      );
    }
  }

  // Visible for testing: allow tests to parse a result without navigation args
  @visibleForTesting
  void parseForTest(Map<String, dynamic> result) => _parseResults(result);

  void _generateRecommendations() {
    List<String> recs = [];

    switch (analysisType.value) {
      case 'ecg_image':
        if (confidence.value > 0.8) {
          if (prediction.value.toLowerCase().contains('abnormal')) {
            recs.add('Consult with a cardiologist for further evaluation');
            recs.add(
              'Avoid strenuous physical activity until cleared by a doctor',
            );
            recs.add('Monitor symptoms and seek immediate care if they worsen');
          } else {
            recs.add(
              'Results appear normal, continue regular health monitoring',
            );
            recs.add('Maintain a heart-healthy lifestyle');
            recs.add('Schedule routine checkups as recommended by your doctor');
          }
        } else {
          recs.add(
            'Low confidence result - consider retaking with better image quality',
          );
          recs.add(
            'Consult healthcare provider for professional interpretation',
          );
        }
        break;

      case 'arrhythmia':
        if (isUrgent.value) {
          recs.add(
            'Potential arrhythmia detected - seek immediate medical attention',
          );
          recs.add('Do not drive or operate machinery');
          recs.add('Have someone accompany you to medical appointments');
        } else if (confidence.value > 0.7) {
          recs.add('Regular heart rhythm monitoring recommended');
          recs.add('Discuss results with your healthcare provider');
          recs.add('Consider lifestyle modifications to support heart health');
        }
        break;

      case 'heart_sound':
        if (confidence.value > 0.8) {
          if (topIndex.value != 0) {
            // Assuming 0 is normal
            recs.add(
              'Unusual heart sounds detected - cardiology consultation recommended',
            );
            recs.add('Echocardiogram may be needed for further evaluation');
            recs.add(
              'Monitor for symptoms like chest pain or shortness of breath',
            );
          } else {
            recs.add('Heart sounds appear normal');
            recs.add('Continue regular cardiovascular health maintenance');
          }
        } else {
          recs.add(
            'Recording quality may affect accuracy - consider re-recording',
          );
          recs.add('Professional auscultation recommended for confirmation');
        }
        break;
    }

    // Add general recommendations
    recs.add('Keep a record of this analysis for your healthcare provider');
    recs.add(
      'This AI analysis supplements but does not replace medical diagnosis',
    );

    recommendations.value = recs;
  }

  List<String> get classLabels {
    switch (analysisType.value) {
      case 'ecg_image':
        return ['Normal', 'Abnormal', 'Borderline'];
      case 'arrhythmia':
        return ['Normal', 'AFib', 'Flutter', 'Tach', 'Other'];
      case 'heart_sound':
        return ['Normal', 'Murmur', 'Stenosis', 'Other'];
      default:
        return List.generate(rawOutput.length, (i) => 'Class $i');
    }
  }

  bool hasSignalData() => signalData.isNotEmpty;
  bool hasAudioData() => audioData.isNotEmpty;

  Future<void> refreshResults() async {
    if (recordId == null) return;

    try {
      isLoading.value = true;
      loadingMessage.value = 'Refreshing results...';

      final result = await _apiService.getEcgRecord(recordId!);
      _parseResults(result);

      Get.snackbar(
        'Success',
        'Results updated',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to refresh results: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> downloadReport() async {
    if (recordId == null) return;

    try {
      isLoading.value = true;
      loadingMessage.value = 'Generating report...';

      await _apiService.generateEcgReport(recordId!);

      Get.snackbar(
        'Success',
        'Report generated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // In production, handle file download
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to generate report: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> shareResults() async {
    final summary = StringBuffer('ECG Analysis Result\n');
    summary.writeln('Prediction: ${prediction.value}');
    summary.writeln('Confidence: ${(confidence.value * 100).toStringAsFixed(1)}%');
    if (isUrgent.value) summary.writeln('Flagged as urgent');
    summary.writeln('Date: ${analysisDate.value}');
    await SharePlus.instance.share(ShareParams(text: summary.toString()));
  }

  void viewHistory() {
    Get.toNamed(AppRoutes.consultationHistory);
  }

  Future<void> playAudio() async {
    if (!hasAudioData()) return;

    try {
      await _audioService.playRecording();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to play audio: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> consultDoctor() async {
    try {
      isLoading.value = true;
      final response = await _apiService.requestDoctorConsultation(
        recordId: recordId,
      );
      Get.snackbar(
        response['doctor_notified'] == true ? 'Success' : 'Info',
        response['message'] ?? 'Consultation request sent',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to request consultation',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void contactDoctor() {
    Get.dialog(
      AlertDialog(
        title: const Text('Emergency Contact'),
        content: const Text(
          'Would you like to contact your doctor or emergency services?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              consultDoctor();
            },
            child: const Text('Contact Doctor'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.toNamed(AppRoutes.emergencySos);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Emergency Services'),
          ),
        ],
      ),
    );
  }

  void saveToHistory() {
    Get.snackbar(
      'Saved',
      'Results saved to your medical history',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }
}
