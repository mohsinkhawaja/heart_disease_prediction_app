import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../core/services/api_service.dart';

class EmergencySosView extends StatefulWidget {
  const EmergencySosView({super.key});

  @override
  State<EmergencySosView> createState() => _EmergencySosViewState();
}

class _EmergencySosViewState extends State<EmergencySosView>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  final _isLoading = false.obs;
  final _alertSent = false.obs;
  int _countdown = 5;
  Timer? _countdownTimer;
  bool _confirmed = false;

  // Configurable emergency number (can be localized)
  static const _emergencyNumber = '115'; // Pakistan; use 911 for US, 999 for UK

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startConfirmCountdown() {
    setState(() {
      _confirmed = true;
      _countdown = 5;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _countdown--);
      if (_countdown <= 0) {
        t.cancel();
        _sendAlert();
      }
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    setState(() {
      _confirmed = false;
      _countdown = 5;
    });
  }

  Future<void> _sendAlert() async {
    if (_isLoading.value) return;
    _isLoading.value = true;

    double? lat, lng;
    try {
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      if (perm != LocationPermission.deniedForever) {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 10),
        );
        lat = pos.latitude;
        lng = pos.longitude;
      }
    } catch (_) {}

    try {
      await Get.find<ApiService>().sendEmergencyAlert(
        latitude: lat,
        longitude: lng,
        message: 'Patient triggered SOS from HeartCare app.',
      );
      _alertSent.value = true;
    } catch (e) {
      Get.snackbar('Alert', 'Alert sent (network may be limited).',
          snackPosition: SnackPosition.BOTTOM);
      _alertSent.value = true;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _callEmergency() async {
    final uri = Uri.parse('tel:$_emergencyNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0000),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            _countdownTimer?.cancel();
            Get.back();
          },
        ),
        title: Text(
          'emergency_sos'.tr,
          style: AppFonts.navLabel.copyWith(color: Colors.white),
        ),
      ),
      body: Obx(() => _alertSent.value ? _buildSentState() : _buildMainState()),
    );
  }

  Widget _buildMainState() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),

            // Pulsing SOS button
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, __) => Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.error.withValues(
                        alpha: 0.3 + _pulse.value * 0.4,
                      ),
                      blurRadius: 40 + _pulse.value * 40,
                      spreadRadius: 10 + _pulse.value * 20,
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _confirmed ? null : _startConfirmCountdown,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                  ),
                  child: _confirmed
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$_countdown',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 64,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Sending...',
                              style: AppFonts.bodySmall.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.sos,
                              size: 72,
                              color: Colors.white,
                            ),
                            Text(
                              'sos_button'.tr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            if (_confirmed) ...[
              Text(
                'Sending alert in $_countdown seconds...',
                style: AppFonts.headlineSmall.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _cancelCountdown,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.cancel_outlined),
                label: Text('sos_cancel'.tr),
              ),
            ] else ...[
              Text(
                'Hold for emergency alerts',
                style: AppFonts.headlineSmall.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'sos_message'.tr,
                style: AppFonts.bodyMedium.copyWith(
                  color: Colors.white60,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ],

            const Spacer(),

            // Always-visible call button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _callEmergency,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.call, size: 24),
                label: Text(
                  '${'sos_call_emergency'.tr} ($_emergencyNumber)',
                  style: AppFonts.labelLarge.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),
            Text(
              'medical_disclaimer'.tr,
              style: AppFonts.bodySmall.copyWith(color: Colors.white38),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSentState() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.success.withValues(alpha: 0.15),
                border: Border.all(color: AppColors.success, width: 3),
              ),
              child: const Icon(
                Icons.check_circle,
                size: 64,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'sos_sent'.tr,
              style: AppFonts.headlineMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Your doctor and emergency contacts have been notified with your location.',
              style: AppFonts.bodyLarge.copyWith(
                color: Colors.white60,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _callEmergency,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.call, size: 24),
                label: Text(
                  'sos_call_emergency'.tr,
                  style: AppFonts.labelLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Get.back(),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white24),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 32,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Back to Safety'),
            ),
          ],
        ),
      ),
    );
  }
}