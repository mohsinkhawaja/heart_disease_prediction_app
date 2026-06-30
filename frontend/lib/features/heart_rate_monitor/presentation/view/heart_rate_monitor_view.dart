import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../data/heart_rate_result.dart';
import '../viewmodels/heart_rate_monitor_viewmodel.dart';
import '../../../../routes/app_routes.dart';

class HeartRateMonitorView extends GetView<HeartRateMonitorViewModel> {
  const HeartRateMonitorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Heart Rate Monitor',
          style: AppFonts.navLabel.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () => Get.toNamed(AppRoutes.heartRateHistory),
            tooltip: 'View History',
          ),
        ],
      ),
      body: Obx(() => _buildBody()),
    );
  }

  Widget _buildBody() {
    switch (controller.state.value) {
      case MonitorState.idle:
        return _buildIdleState();
      case MonitorState.requestingPermission:
        return _buildLoading('Initializing camera...');
      case MonitorState.measuring:
        return _buildMeasuringState();
      case MonitorState.processing:
        return _buildLoading('Analyzing your heart rate...');
      case MonitorState.result:
        return _buildResultState(controller.result.value!);
      case MonitorState.error:
        return _buildErrorState();
    }
  }

  // ─────────────────────────────── IDLE ────────────────────────────────────

  Widget _buildIdleState() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated heart icon
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.9, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOut,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: child,
              ),
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.secondary.withValues(alpha: 0.3),
                      AppColors.secondary.withValues(alpha: 0.05),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.favorite,
                  size: 72,
                  color: AppColors.secondary,
                ),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              'Camera Heart Rate Monitor',
              style: AppFonts.headlineSmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Place your fingertip firmly over the back camera lens. '
              'Keep your hand still during the 30-second measurement.',
              style: AppFonts.bodyMedium.copyWith(
                color: Colors.white70,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildInstructionStep(
              '1',
              'Cover the camera + flash with your fingertip',
              Icons.camera_alt_outlined,
            ),
            const SizedBox(height: 12),
            _buildInstructionStep(
              '2',
              'Hold still for 30 seconds',
              Icons.timer_outlined,
            ),
            const SizedBox(height: 12),
            _buildInstructionStep(
              '3',
              'Get instant heart rate + rhythm analysis',
              Icons.monitor_heart_outlined,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.startMeasurement,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
                icon: const Icon(Icons.play_arrow, size: 28),
                label: Text(
                  'Start Measurement',
                  style: AppFonts.labelLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.orange, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'For informational use only. Not a substitute for a medical ECG.',
                      style: AppFonts.bodySmall.copyWith(color: Colors.white54),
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

  Widget _buildInstructionStep(String number, String text, IconData icon) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.secondary.withValues(alpha: 0.15),
            border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
          ),
          child: Center(
            child: Text(
              number,
              style: AppFonts.labelLarge.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Icon(icon, color: Colors.white54, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppFonts.bodyMedium.copyWith(color: Colors.white70),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────── MEASURING ───────────────────────────────

  Widget _buildMeasuringState() {
    return SafeArea(
      child: Column(
        children: [
          // Camera preview
          Expanded(
            flex: 4,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Camera feed
                controller.cameraController != null &&
                        controller.cameraController!.value.isInitialized
                    ? SizedBox.expand(
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: controller.cameraController!.value.previewSize!.height,
                            height: controller.cameraController!.value.previewSize!.width,
                            child: CameraPreview(controller.cameraController!),
                          ),
                        ),
                      )
                    : const SizedBox.expand(child: ColoredBox(color: Colors.black)),

                // Finger placement guide
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.7),
                      width: 3,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.fingerprint,
                      color: Colors.white54,
                      size: 64,
                    ),
                  ),
                ),

                // Countdown overlay
                Positioned(
                  top: 16,
                  right: 16,
                  child: Obx(() => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer, color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${controller.countdown.value}s',
                          style: AppFonts.labelLarge.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  )),
                ),
              ],
            ),
          ),

          // Live BPM + waveform
          Expanded(
            flex: 3,
            child: Container(
              color: const Color(0xFF0D0D0D),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Live BPM
                  Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.favorite,
                        color: AppColors.secondary,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        controller.currentBpm.value > 0
                            ? '${controller.currentBpm.value.round()} BPM'
                            : 'Detecting...',
                        style: AppFonts.headlineMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )),
                  const SizedBox(height: 12),

                  // Live waveform
                  Expanded(
                    child: Obx(() {
                      final buf = controller.signalBuffer;
                      if (buf.length < 5) {
                        return Center(
                          child: Text(
                            'Place finger on camera...',
                            style: AppFonts.bodyMedium.copyWith(
                              color: Colors.white38,
                            ),
                          ),
                        );
                      }
                      final minVal = buf.reduce(math.min);
                      final maxVal = buf.reduce(math.max);
                      final range = (maxVal - minVal).abs();
                      if (range < 0.1) {
                        return Center(
                          child: Text(
                            'Detecting pulse... keep finger still',
                            style: AppFonts.bodySmall.copyWith(color: Colors.white38),
                          ),
                        );
                      }

                      final spots = buf
                          .asMap()
                          .entries
                          .map((e) => FlSpot(
                                e.key.toDouble(),
                                ((e.value - minVal) / range * 2) - 1,
                              ))
                          .toList();

                      return LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: const FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color: AppColors.secondary,
                              barWidth: 2,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.secondary.withValues(alpha: 0.15),
                              ),
                            ),
                          ],
                          minY: -1.5,
                          maxY: 1.5,
                        ),
                        duration: const Duration(milliseconds: 50),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Keep your finger firmly on the camera lens',
                    style: AppFonts.bodySmall.copyWith(color: Colors.white38),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────── RESULT ──────────────────────────────────

  Widget _buildResultState(HeartRateResult result) {
    final isNormal = result.rhythmStatus == 'normal';
    final statusColor = isNormal
        ? AppColors.success
        : (result.rhythmStatus == 'irregular' ? AppColors.error : AppColors.warning);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // BPM circle
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    statusColor.withValues(alpha: 0.25),
                    statusColor.withValues(alpha: 0.05),
                  ],
                ),
                border: Border.all(color: statusColor.withValues(alpha: 0.6), width: 3),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite, color: statusColor, size: 32),
                  Text(
                    result.bpmDisplay,
                    style: AppFonts.headlineLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 48,
                    ),
                  ),
                  Text(
                    'BPM',
                    style: AppFonts.labelMedium.copyWith(color: Colors.white60),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Rhythm badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: statusColor.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isNormal ? Icons.check_circle : Icons.warning_amber,
                    color: statusColor,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    result.rhythmLabel,
                    style: AppFonts.labelLarge.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Heart Rate',
                    '${result.bpmDisplay} BPM',
                    Icons.favorite_outlined,
                    AppColors.secondary,
                    _bpmCategory(result.bpm),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'HRV',
                    result.hrvMs != null ? '${result.hrvMs!.round()} ms' : 'N/A',
                    Icons.waves_outlined,
                    AppColors.primary,
                    result.hrvMs != null
                        ? (result.hrvMs! > 20 ? 'Good' : 'Low')
                        : 'Not measured',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Advice card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: statusColor.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What this means',
                    style: AppFonts.labelLarge.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result.advice,
                    style: AppFonts.bodyMedium.copyWith(
                      color: Colors.white70,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            if (result.isIrregular) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.upload_file, color: AppColors.error, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Irregular rhythm detected',
                            style: AppFonts.labelMedium.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'We recommend uploading a hospital ECG for full AI analysis.',
                            style: AppFonts.bodySmall.copyWith(color: Colors.white60),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Action buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.saveResult,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  'Save to Health History',
                  style: AppFonts.labelLarge.copyWith(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.retake,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white30),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Measure Again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Get.toNamed(AppRoutes.ecgUpload),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      side: BorderSide(color: AppColors.secondary.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.upload_file, size: 18),
                    label: const Text('Upload ECG'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    String sub,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppFonts.headlineSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: AppFonts.bodySmall.copyWith(color: Colors.white54),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: AppFonts.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _bpmCategory(double bpm) {
    if (bpm < 50) return 'Very Low';
    if (bpm < 60) return 'Low (Bradycardia)';
    if (bpm <= 100) return 'Normal Range';
    if (bpm <= 120) return 'Elevated';
    return 'High (Tachycardia)';
  }

  // ─────────────────────────────── LOADING/ERROR ───────────────────────────

  Widget _buildLoading(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.secondary),
          const SizedBox(height: 20),
          Text(
            message,
            style: AppFonts.bodyLarge.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 64),
            const SizedBox(height: 20),
            Obx(() => Text(
              controller.errorMessage.value,
              style: AppFonts.bodyLarge.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            )),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: controller.retake,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}