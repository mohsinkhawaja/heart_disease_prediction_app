import 'dart:async';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart';
import '../../data/heart_rate_result.dart';

enum MonitorState { idle, requestingPermission, measuring, processing, result, error }

class HeartRateMonitorViewModel extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final Rx<MonitorState> state = MonitorState.idle.obs;
  final RxString errorMessage = ''.obs;
  final RxInt countdown = 30.obs;
  final RxDouble currentBpm = 0.0.obs;

  // Live signal for the waveform chart (last 150 samples)
  final RxList<double> signalBuffer = <double>[].obs;

  // Final result after processing
  final Rx<HeartRateResult?> result = Rx<HeartRateResult?>(null);

  // Camera
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  CameraController? get cameraController => _cameraController;

  // Raw PPG signal samples (mean brightness per frame)
  final List<double> _rawSignal = [];
  final List<int> _frameTimestamps = [];

  Timer? _measurementTimer;
  Timer? _countdownTimer;

  static const int _measurementSeconds = 30;
  static const int _minSamplesForAnalysis = 150;

  @override
  void onClose() {
    _disposeCamera();
    _measurementTimer?.cancel();
    _countdownTimer?.cancel();
    super.onClose();
  }

  Future<void> startMeasurement() async {
    state.value = MonitorState.requestingPermission;
    errorMessage.value = '';
    result.value = null;
    _rawSignal.clear();
    _frameTimestamps.clear();
    signalBuffer.clear();
    countdown.value = _measurementSeconds;
    currentBpm.value = 0;

    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        back,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _cameraController!.initialize();

      // Turn on flash to illuminate fingertip
      await _cameraController!.setFlashMode(FlashMode.torch);

      _isCameraInitialized = true;
      state.value = MonitorState.measuring;

      // Start collecting frames
      await _cameraController!.startImageStream(_onFrame);

      // Countdown timer
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        countdown.value--;
        if (countdown.value <= 0) {
          t.cancel();
          _finishMeasurement();
        }
      });
    } on CameraException catch (e) {
      errorMessage.value = 'Camera error: ${e.description}';
      state.value = MonitorState.error;
    } catch (e) {
      errorMessage.value = 'Could not start camera. Please check permissions.';
      state.value = MonitorState.error;
    }
  }

  void _onFrame(CameraImage image) {
    final brightness = _extractBrightness(image);
    _rawSignal.add(brightness);
    _frameTimestamps.add(DateTime.now().millisecondsSinceEpoch);

    // Update live waveform (keep last 150 samples for chart)
    if (signalBuffer.length >= 150) signalBuffer.removeAt(0);
    signalBuffer.add(brightness);

    // Provide live BPM estimate after enough data
    if (_rawSignal.length > 60) {
      final liveBpm = _estimateBpmSimple(_rawSignal.sublist(_rawSignal.length - 60));
      if (liveBpm > 0) currentBpm.value = liveBpm;
    }
  }

  double _extractBrightness(CameraImage image) {
    // Use Y plane (luminance) from YUV420 format
    // Downsample by taking every 10th pixel for performance
    final yPlane = image.planes[0].bytes;
    int sum = 0;
    int count = 0;
    for (int i = 0; i < yPlane.length; i += 10) {
      sum += yPlane[i];
      count++;
    }
    return count > 0 ? sum / count : 0.0;
  }

  double _estimateBpmSimple(List<double> signal) {
    if (signal.length < 30) return 0;
    final smoothed = _movingAverage(signal, 5);
    final peaks = _findPeaks(smoothed);
    if (peaks.length < 2) return 0;

    final intervals = <double>[];
    for (int i = 1; i < peaks.length; i++) {
      intervals.add((peaks[i] - peaks[i - 1]).toDouble());
    }
    final meanInterval = intervals.reduce((a, b) => a + b) / intervals.length;
    // frames are at ~30fps
    const fps = 30.0;
    final bpm = 60.0 / (meanInterval / fps);
    return bpm.clamp(40.0, 220.0);
  }

  Future<void> _finishMeasurement() async {
    await _cameraController?.stopImageStream();
    await _disposeCamera();
    state.value = MonitorState.processing;

    if (_rawSignal.length < _minSamplesForAnalysis) {
      errorMessage.value = 'Not enough data collected. Keep your finger firmly on the camera lens.';
      state.value = MonitorState.error;
      return;
    }

    final analysisResult = _analyzeSignal(_rawSignal, _frameTimestamps);
    result.value = analysisResult;
    state.value = MonitorState.result;
  }

  HeartRateResult _analyzeSignal(List<double> signal, List<int> timestamps) {
    // 1. Smooth the signal
    final smoothed = _movingAverage(signal, 7);

    // 2. Normalize (zero-mean)
    final mean = smoothed.reduce((a, b) => a + b) / smoothed.length;
    final normalized = smoothed.map((v) => v - mean).toList();

    // 3. Find peaks
    final peaks = _findPeaks(normalized);

    double bpm = 70.0; // fallback
    double? hrvMs;
    bool isIrregular = false;

    if (peaks.length >= 3) {
      // Calculate actual time intervals using timestamps
      final intervals = <double>[];
      for (int i = 1; i < peaks.length; i++) {
        final dt = (timestamps[peaks[i]] - timestamps[peaks[i - 1]]).toDouble();
        intervals.add(dt); // ms
      }

      final meanInterval = intervals.reduce((a, b) => a + b) / intervals.length;
      bpm = (60000.0 / meanInterval).clamp(30.0, 220.0);

      // HRV = standard deviation of intervals in ms
      if (intervals.length >= 3) {
        final variance = intervals
            .map((i) => math.pow(i - meanInterval, 2))
            .reduce((a, b) => a + b) /
            intervals.length;
        hrvMs = math.sqrt(variance);

        // Irregular rhythm: coefficient of variation > 15%
        final cv = (hrvMs! / meanInterval) * 100;
        isIrregular = cv > 15;
      }
    }

    String rhythmStatus = 'normal';
    if (isIrregular) {
      rhythmStatus = 'irregular';
    } else if (bpm < 60) {
      rhythmStatus = 'bradycardia';
    } else if (bpm > 100) {
      rhythmStatus = 'tachycardia';
    }

    return HeartRateResult(
      bpm: bpm,
      hrvMs: hrvMs,
      rhythmStatus: rhythmStatus,
      isIrregular: isIrregular,
      measuredAt: DateTime.now(),
    );
  }

  List<double> _movingAverage(List<double> signal, int window) {
    final result = <double>[];
    for (int i = 0; i < signal.length; i++) {
      final start = math.max(0, i - window ~/ 2);
      final end = math.min(signal.length, i + window ~/ 2 + 1);
      final slice = signal.sublist(start, end);
      result.add(slice.reduce((a, b) => a + b) / slice.length);
    }
    return result;
  }

  List<int> _findPeaks(List<double> signal) {
    final peaks = <int>[];
    final mean = signal.reduce((a, b) => a + b) / signal.length;
    const minDistance = 15; // minimum frames between peaks (~2fps apart = max 180 BPM)

    for (int i = 1; i < signal.length - 1; i++) {
      if (signal[i] > signal[i - 1] &&
          signal[i] > signal[i + 1] &&
          signal[i] > mean * 0.3) {
        // Enforce minimum distance between peaks
        if (peaks.isEmpty || (i - peaks.last) >= minDistance) {
          peaks.add(i);
        } else if (signal[i] > signal[peaks.last]) {
          // Replace last peak with higher one
          peaks[peaks.length - 1] = i;
        }
      }
    }
    return peaks;
  }

  Future<void> saveResult() async {
    if (result.value == null) return;
    try {
      await _api.saveHeartRate(result.value!.toJson()..['measurement_duration_s'] = _measurementSeconds);
      Get.snackbar('Saved', 'Heart rate saved to your health history.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withValues(alpha: 0.9),
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Save Failed', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  void retake() {
    _rawSignal.clear();
    _frameTimestamps.clear();
    signalBuffer.clear();
    result.value = null;
    currentBpm.value = 0;
    countdown.value = _measurementSeconds;
    state.value = MonitorState.idle;
  }

  Future<void> _disposeCamera() async {
    if (_isCameraInitialized) {
      try {
        await _cameraController?.setFlashMode(FlashMode.off);
      } catch (_) {}
      await _cameraController?.dispose();
      _cameraController = null;
      _isCameraInitialized = false;
    }
  }
}
