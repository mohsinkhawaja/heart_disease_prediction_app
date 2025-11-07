import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class AudioService extends GetxService {
  static const MethodChannel _channel = MethodChannel('audio_recording');

  bool _isRecording = false;
  List<double>? _lastRecording;

  @override
  void onInit() {
    super.onInit();
    _setupMethodCallHandler();
  }

  void _setupMethodCallHandler() {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onAudioData':
          // Handle real-time audio data if needed
          break;
        case 'onRecordingComplete':
          final audioData = call.arguments['audioData'] as List<dynamic>;
          _lastRecording = audioData.cast<double>();
          break;
      }
    });
  }

  Future<void> startRecording() async {
    try {
      // Check microphone permission
      final permission = await Permission.microphone.request();
      if (!permission.isGranted) {
        throw Exception('Microphone permission denied');
      }

      _isRecording = true;

      // For now, we'll simulate recording with mock data
      // In production, integrate with native audio recording
      await _simulateRecording();
    } catch (e) {
      _isRecording = false;
      rethrow;
    }
  }

  Future<List<double>?> stopRecording() async {
    try {
      _isRecording = false;

      // In production, call native method to stop recording
      // await _channel.invokeMethod('stopRecording');

      return _lastRecording;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> playRecording() async {
    if (_lastRecording == null) {
      throw Exception('No recording available to play');
    }

    try {
      // In production, call native method to play audio
      // await _channel.invokeMethod('playAudio', {'audioData': _lastRecording});

      // For now, just simulate playback
      Get.snackbar(
        'Playing',
        'Audio playback started',
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      rethrow;
    }
  }

  // Simulate recording for development
  Future<void> _simulateRecording() async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Generate mock heart sound data
    List<double> mockData = [];
    for (int i = 0; i < 44100; i++) {
      // 1 second at 44.1kHz
      double time = i / 44100.0;
      // Simulate heartbeat pattern
      double heartbeat = 0.0;
      if (time % 0.8 < 0.1) {
        heartbeat = (time % 0.8) / 0.1 * 0.8;
      } else if (time % 0.8 < 0.2) {
        heartbeat = 0.8 - ((time % 0.8 - 0.1) / 0.1 * 0.8);
      }

      // Add some noise
      double noise =
          (DateTime.now().millisecondsSinceEpoch % 1000) / 1000.0 * 0.1 - 0.05;
      mockData.add(heartbeat + noise);
    }

    _lastRecording = mockData;
  }

  bool get isRecording => _isRecording;

  @override
  void onClose() {
    if (_isRecording) {
      stopRecording();
    }
    super.onClose();
  }
}
