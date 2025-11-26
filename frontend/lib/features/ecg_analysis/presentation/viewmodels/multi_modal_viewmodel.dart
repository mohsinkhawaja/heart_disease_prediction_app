import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:convert';
import 'package:frontend/core/services/audio_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:universal_io/io.dart';

class MultiModalViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final AudioService _audioService = Get.put(AudioService());

  // Form controllers
  final symptomsController = TextEditingController();
  final notesController = TextEditingController();

  // Observable properties
  final selectedAnalysisType = 'ecg_image'.obs;
  final selectedFile = Rx<XFile?>(null);
  final signalData = <double>[].obs;
  final audioData = <double>[].obs;
  final isLoading = false.obs;
  final loadingMessage = 'Processing...'.obs;
  final isRecording = false.obs;
  final recordingDuration = Duration.zero.obs;

  @override
  void onClose() {
    symptomsController.dispose();
    notesController.dispose();
    // AudioService handles its own cleanup in onClose()
    super.onClose();
  }

  void selectAnalysisType(String type) {
    selectedAnalysisType.value = type;
    // Clear previous selections when switching types
    selectedFile.value = null;
    signalData.clear();
    audioData.clear();
  }

  Future<void> selectFile() async {
    if (selectedAnalysisType.value == 'ecg_image') {
      await _selectImageFile();
    }
  }

  Future<void> _selectImageFile() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        selectedFile.value = pickedFile;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to select image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void removeFile() {
    selectedFile.value = null;
  }

  Future<void> selectSignalFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        String content = await file.readAsString();

        // Parse CSV/text file to extract numeric values
        List<double> values = [];
        List<String> lines = content.split('\n');

        for (String line in lines) {
          if (line.trim().isNotEmpty) {
            List<String> parts = line.split(',');
            for (String part in parts) {
              double? value = double.tryParse(part.trim());
              if (value != null) {
                values.add(value);
              }
            }
          }
        }

        if (values.length < 50) {
          Get.snackbar(
            'Error',
            'Insufficient signal data. Need at least 50 data points.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }

        // Limit to expected length for arrhythmia model (187 points)
        if (values.length > 187) {
          values = values.sublist(0, 187);
        }

        signalData.value = values;

        Get.snackbar(
          'Success',
          'Signal data loaded: ${values.length} points',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load signal file: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void clearSignalData() {
    signalData.clear();
  }

  Future<void> startRecording() async {
    try {
      // Request microphone permission
      PermissionStatus permission = await Permission.microphone.request();
      if (!permission.isGranted) {
        Get.snackbar(
          'Permission Denied',
          'Microphone permission is required for recording',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      isRecording.value = true;
      recordingDuration.value = Duration.zero;

      // Start recording timer
      _startRecordingTimer();

      // Start actual recording
      await _audioService.startRecording();
    } catch (e) {
      isRecording.value = false;
      Get.snackbar(
        'Error',
        'Failed to start recording: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _startRecordingTimer() {
    Future.doWhile(() async {
      if (!isRecording.value) return false;

      await Future.delayed(const Duration(seconds: 1));
      if (isRecording.value) {
        recordingDuration.value =
            recordingDuration.value + const Duration(seconds: 1);

        // Auto-stop after 30 seconds
        if (recordingDuration.value.inSeconds >= 30) {
          await stopRecording();
          return false;
        }
      }
      return isRecording.value;
    });
  }

  Future<void> stopRecording() async {
    try {
      isRecording.value = false;

      // Get recorded audio data
      List<double>? recordedData = await _audioService.stopRecording();

      if (recordedData != null && recordedData.isNotEmpty) {
        // Process audio to extract features (simplified)
        audioData.value = _processAudioFeatures(recordedData);

        Get.snackbar(
          'Success',
          'Recording completed: ${recordingDuration.value.inSeconds}s',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'No audio data recorded',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      isRecording.value = false;
      Get.snackbar(
        'Error',
        'Failed to stop recording: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  List<double> _processAudioFeatures(List<double> rawAudio) {
    // Simplified audio feature extraction
    // In production, this should use proper DSP techniques
    List<double> features = [];

    // Downsample to 3000 features for heart sound model
    int targetLength = 3000;
    int step = (rawAudio.length / targetLength).ceil();

    for (
      int i = 0;
      i < rawAudio.length && features.length < targetLength;
      i += step
    ) {
      if (i < rawAudio.length) {
        features.add(rawAudio[i]);
      }
    }

    // Pad or truncate to exact length
    while (features.length < targetLength) {
      features.add(0.0);
    }
    if (features.length > targetLength) {
      features = features.sublist(0, targetLength);
    }

    return features;
  }

  Future<void> playRecording() async {
    try {
      await _audioService.playRecording();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to play recording: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void clearRecording() {
    audioData.clear();
    recordingDuration.value = Duration.zero;
  }

  bool canAnalyze() {
    switch (selectedAnalysisType.value) {
      case 'ecg_image':
        return selectedFile.value != null;
      case 'arrhythmia':
        return signalData.isNotEmpty;
      case 'heart_sound':
        return audioData.isNotEmpty;
      default:
        return false;
    }
  }

  Future<void> performAnalysis() async {
    if (!canAnalyze()) {
      Get.snackbar(
        'Error',
        'Please provide data for analysis',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      switch (selectedAnalysisType.value) {
        case 'ecg_image':
          await _analyzeImage();
          break;
        case 'arrhythmia':
          await _analyzeSignal();
          break;
        case 'heart_sound':
          await _analyzeAudio();
          break;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Analysis failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _analyzeImage() async {
    loadingMessage.value = 'Uploading and analyzing ECG image...';

    final result = await _apiService.uploadEcg(
      selectedFile.value!,
      symptoms:
          symptomsController.text.isEmpty ? null : symptomsController.text,
      patientNotes: notesController.text.isEmpty ? null : notesController.text,
      priorityLevel: 'normal',
    );

    // Navigate to results with the ECG record data
    Get.toNamed(
      AppRoutes.ecgResults,
      arguments: {
        'analysisType': 'ecg_image',
        'result': result,
        'recordId': result['id'],
      },
    );
  }

  Future<void> _analyzeSignal() async {
    loadingMessage.value = 'Analyzing arrhythmia signal...';

    final result = await _apiService.post(
      '/api/ecg/upload-signal',
      data: {'data': signalData.toList()},
    );

    Get.toNamed(
      AppRoutes.ecgResults,
      arguments: {
        'analysisType': 'arrhythmia',
        'result': result,
        'recordId': result['id'],
        'signalData': signalData.toList(),
      },
    );
  }

  Future<void> _analyzeAudio() async {
    loadingMessage.value = 'Analyzing heart sound...';

    final result = await _apiService.post(
      '/api/ecg/upload-heart-sound',
      data: {'data': audioData.toList()},
    );

    Get.toNamed(
      AppRoutes.ecgResults,
      arguments: {
        'analysisType': 'heart_sound',
        'result': result,
        'recordId': result['id'],
        'audioData': audioData.toList(),
      },
    );
  }
}
