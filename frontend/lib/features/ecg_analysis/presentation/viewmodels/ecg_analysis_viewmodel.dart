import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/features/patient_dashboard/dashboard/presentation/viewmodel/patient_home_viewmodel.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
// ignore: avoid_web_libraries_in_flutter
import 'package:universal_html/html.dart' as html;
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/models/ecg_record.dart';
import '../../../../routes/app_routes.dart';

class ECGAnalysisViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final ImagePicker _imagePicker = ImagePicker();

  // Form key and controllers
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController symptomsController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  // Observable properties
  final RxBool isLoading = false.obs;
  final RxString loadingMessage = 'Please wait...'.obs;
  final Rx<XFile?> selectedFile = Rx<XFile?>(null);
  final RxString selectedPriority = 'normal'.obs;
  final Rx<ECGRecord?> analysisResult = Rx<ECGRecord?>(null);

  // Priority options
  final List<Map<String, dynamic>> priorityOptions = [
    {'value': 'low', 'label': 'Low Priority', 'color': AppColors.success},
    {'value': 'normal', 'label': 'Normal Priority', 'color': AppColors.info},
    {'value': 'high', 'label': 'High Priority', 'color': AppColors.warning},
    {'value': 'urgent', 'label': 'Urgent', 'color': AppColors.error},
  ];

  @override
  void onClose() {
    notesController.dispose();
    super.onClose();
  }

  // Symptom selection (single) replacing free text
  final RxString selectedSymptom = ''.obs;
  final List<String> symptomOptions = [
    'Chest Pain',
    'Shortness of Breath',
    'Palpitations',
    'Dizziness',
    'Fatigue',
    'Fainting',
    'None',
  ];

  /// Select file from camera or gallery (corrected logic)
  Future<void> selectFile() async {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select ECG Source',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('Take Photo'),
              subtitle: const Text('Capture ECG with camera'),
              onTap: () {
                Get.back();
                takePhoto(); // Now calls the class method
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppColors.primary,
              ),
              title: const Text('Choose from Gallery'),
              subtitle: const Text('Select from device storage'),
              onTap: () {
                Get.back();
                selectFromGallery(); // Now calls the class method
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Take photo from camera (moved to class level)
  Future<void> takePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 90,
      );
      if (image != null) {
        selectedFile.value = image;
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Failed to take photo: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Select from gallery (moved to class level)
  Future<void> selectFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 90,
      );
      if (image != null) {
        selectedFile.value = image;
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Failed to select image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Remove selected file
  void removeFile() {
    selectedFile.value = null;
  }

  /// Upload ECG and start analysis
  Future<void> uploadAndAnalyze() async {
    if (selectedFile.value == null) {
      Get.snackbar(
        AppStrings.error,
        'Please select an ECG file first',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    try {
      isLoading.value = true;
      loadingMessage.value = 'Uploading ECG file...';
      final uploadResponse = await _apiService.uploadEcg(
        selectedFile.value!,
        symptoms:
            selectedSymptom.value.isEmpty || selectedSymptom.value == 'None'
                ? null
                : selectedSymptom.value,
        patientNotes:
            notesController.text.trim().isEmpty
                ? null
                : notesController.text.trim(),
        priorityLevel: selectedPriority.value,
      );
      final recordId = uploadResponse['id'];
      if (recordId == null) {
        throw Exception('Failed to get record ID from upload response');
      }
      loadingMessage.value = 'Analyzing ECG with AI...';
      await _apiService.analyzeEcg(recordId);
      final recordResponse = await _apiService.getEcgRecord(recordId);
      analysisResult.value = ECGRecord.fromJson(recordResponse);
      Get.snackbar(
        AppStrings.success,
        'ECG analysis completed successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
      // Pass enhanced data format for EnhancedResultsView
      Get.toNamed(
        AppRoutes.ecgResults,
        arguments: {
          'analysisType': 'ecg_image',
          'result': recordResponse,
          'recordId': recordId,
        },
      );
    } catch (e) {
      // Clear selected file if validation fails
      String errorMessage = e.toString();

      // Check if it's an ECG validation error
      if (errorMessage.contains('doesn\'t appear to be an ECG') ||
          errorMessage.contains('Invalid file type') ||
          errorMessage.contains('grayscale') ||
          errorMessage.contains('waveform') ||
          errorMessage.contains('grid lines')) {
        selectedFile.value = null; // Clear the invalid file
        Get.snackbar(
          'Invalid ECG Image',
          errorMessage.replaceAll('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      } else {
        Get.snackbar(
          AppStrings.error,
          'Analysis failed: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isLoading.value = false;
      loadingMessage.value = 'Please wait...';
    }
  }

  /// Download ECG report
  Future<void> downloadReport() async {
    final record = analysisResult.value;
    if (record == null) return;
    try {
      isLoading.value = true;
      loadingMessage.value = 'Generating report...';

      // Fetch overrides
      Map<String, dynamic>? overrides;
      if (Get.isRegistered<PatientHomeViewModel>()) {
        overrides =
            Get.find<PatientHomeViewModel>().getCurrentReportOverrides();
        if (overrides != null && overrides.isEmpty) overrides = null;
      }

      await _apiService.generateEcgReport(
        record.id,
        includeAiAnalysis: true,
        includeDoctorReview: record.isReviewed,
        includeRecommendations: true,
        overrides: overrides,
        enhanced: true,
      );

      loadingMessage.value = 'Downloading PDF...';
      final response = await _apiService.downloadEcgReportRaw(record.id);
      final bytes = response.bodyBytes;

      if (kIsWeb) {
        // Web download (Now works because of universal_html)
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        html.AnchorElement(href: url)
          ..setAttribute(
            'download',
            'ECG_Report_${record.id}_${DateTime.now().millisecondsSinceEpoch}.pdf',
          )
          ..click();
        html.Url.revokeObjectUrl(url);

        Get.snackbar(
          AppStrings.success,
          'Report downloaded',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        // Mobile: Save to documents directory
        final directory = await getApplicationDocumentsDirectory();
        final filePath =
            '${directory.path}/ECG_Report_${record.id}_${DateTime.now().millisecondsSinceEpoch}.pdf';

        // Use 'io.File' explicitly
        final file = io.File(filePath);
        await file.writeAsBytes(bytes, flush: true);

        Get.snackbar(
          AppStrings.success,
          'Report saved to documents folder',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Failed to download report: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
      loadingMessage.value = 'Please wait...';
    }
  }

  /// Load ECG record for results view
  Future<void> loadECGRecord(int recordId) async {
    try {
      isLoading.value = true;
      final response = await _apiService.getEcgRecord(recordId);
      analysisResult.value = ECGRecord.fromJson(response);
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Failed to load ECG record',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Share ECG results
  Future<void> shareResults() async {
    final record = analysisResult.value;
    if (record == null) return;
    final summary = StringBuffer('ECG Analysis Result\n');
    summary.writeln('Prediction: ${record.aiPrediction ?? "Pending"}');
    if (record.confidenceScore != null) {
      summary.writeln(
        'Confidence: ${(record.confidenceScore! * 100).toStringAsFixed(1)}%',
      );
    }
    summary.writeln('Priority: ${record.priorityLevel}');
    summary.writeln('Date: ${record.createdAt.toLocal().toString().split('.')[0]}');
    if (record.isReviewed && record.doctorDiagnosis != null) {
      summary.writeln('Doctor diagnosis: ${record.doctorDiagnosis}');
    }
    await SharePlus.instance.share(ShareParams(text: summary.toString()));
  }

  /// Consult with doctor (lightweight notify-flow)
  Future<void> consultDoctor() async {
    final record = analysisResult.value;
    try {
      isLoading.value = true;
      final response = await _apiService.requestDoctorConsultation(
        recordId: record?.id,
      );
      Get.snackbar(
        response['doctor_notified'] == true ? AppStrings.success : AppStrings.info,
        response['message'] ?? 'Consultation request sent',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Failed to request consultation',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Reset form
  void resetForm() {
    selectedFile.value = null;
    selectedSymptom.value = '';
    notesController.clear();
    selectedPriority.value = 'normal';
    analysisResult.value = null;
  }

  /// Get priority color
  Color getPriorityColor(String priority) {
    final option = priorityOptions.firstWhere(
      (option) => option['value'] == priority,
      orElse: () => priorityOptions[1], // Default to normal
    );
    return option['color'];
  }

  /// Get priority label
  String getPriorityLabel(String priority) {
    final option = priorityOptions.firstWhere(
      (option) => option['value'] == priority,
      orElse: () => priorityOptions[1], // Default to normal
    );
    return option['label'];
  }
}
