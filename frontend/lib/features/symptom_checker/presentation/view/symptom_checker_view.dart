import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../routes/app_routes.dart';

class _Symptom {
  final String key;
  final String icon;
  final int urgencyWeight; // 0=none, 1=low, 2=medium, 3=critical
  const _Symptom(this.key, this.icon, this.urgencyWeight);
}

class SymptomCheckerView extends StatefulWidget {
  const SymptomCheckerView({super.key});

  @override
  State<SymptomCheckerView> createState() => _SymptomCheckerViewState();
}

class _SymptomCheckerViewState extends State<SymptomCheckerView> {
  static const _symptoms = [
    _Symptom('chest_pain', '💔', 3),
    _Symptom('shortness_breath', '🫁', 3),
    _Symptom('arm_pain', '💪', 3),
    _Symptom('palpitations', '💓', 2),
    _Symptom('dizziness', '😵', 2),
    _Symptom('sweating', '💧', 2),
    _Symptom('fatigue', '😩', 1),
    _Symptom('nausea', '🤢', 1),
    _Symptom('no_symptoms', '✅', 0),
  ];

  final Set<String> _selected = {};
  bool _noSymptoms = false;

  int get _maxWeight => _selected.isEmpty
      ? 0
      : _symptoms
            .where((s) => _selected.contains(s.key))
            .map((s) => s.urgencyWeight)
            .reduce((a, b) => a > b ? a : b);

  String get _priorityLevel {
    final w = _maxWeight;
    if (w >= 3) return 'urgent';
    if (w == 2) return 'high';
    if (w == 1) return 'normal';
    return 'low';
  }

  String get _urgencyKey {
    final w = _maxWeight;
    if (w >= 3) return 'urgency_urgent';
    if (w == 2) return 'urgency_high';
    if (w == 1) return 'urgency_normal';
    return 'urgency_low';
  }

  Color get _urgencyColor {
    final w = _maxWeight;
    if (w >= 3) return AppColors.error;
    if (w == 2) return AppColors.warning;
    if (w == 1) return AppColors.info;
    return AppColors.success;
  }

  void _toggle(String key) {
    setState(() {
      if (key == 'no_symptoms') {
        _noSymptoms = !_noSymptoms;
        _selected.clear();
        if (_noSymptoms) _selected.add('no_symptoms');
      } else {
        _noSymptoms = false;
        _selected.remove('no_symptoms');
        if (_selected.contains(key)) {
          _selected.remove(key);
        } else {
          _selected.add(key);
        }
      }
    });
  }

  void _proceed() {
    final symptomList = _selected.where((s) => s != 'no_symptoms').join(', ');
    Get.toNamed(
      AppRoutes.ecgUpload,
      arguments: {
        'priority_level': _priorityLevel,
        'symptoms': symptomList,
      },
    );
  }

  void _goToSOS() => Get.toNamed(AppRoutes.emergencySos);

  @override
  Widget build(BuildContext context) {
    final hasCritical = _maxWeight >= 3;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text('symptom_checker'.tr, style: AppFonts.navLabel.copyWith(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // Urgency indicator
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            color: _urgencyColor.withValues(alpha: 0.12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Icon(
                  hasCritical ? Icons.warning_amber : Icons.info_outline,
                  color: _urgencyColor,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selected.isEmpty
                        ? 'Select your symptoms to get a priority level'
                        : _urgencyKey.tr,
                    style: AppFonts.labelMedium.copyWith(
                      color: _urgencyColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (hasCritical)
                  TextButton(
                    onPressed: _goToSOS,
                    child: Text(
                      'SOS',
                      style: AppFonts.labelLarge.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'how_feeling'.tr,
                  style: AppFonts.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'select_symptoms'.tr,
                  style: AppFonts.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

          // Symptom grid
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: _symptoms.map((s) {
                final selected = _selected.contains(s.key);
                final color = s.urgencyWeight >= 3
                    ? AppColors.error
                    : s.urgencyWeight == 2
                        ? AppColors.warning
                        : s.urgencyWeight == 1
                            ? AppColors.info
                            : AppColors.success;

                return GestureDetector(
                  onTap: () => _toggle(s.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: selected
                          ? color.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? color
                            : AppColors.border,
                        width: selected ? 2 : 1,
                      ),
                      boxShadow: [
                        if (!selected)
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Text(s.icon, style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              s.key.tr,
                              style: AppFonts.labelMedium.copyWith(
                                color: selected ? color : AppColors.textPrimary,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (selected)
                            Icon(Icons.check_circle, color: color, size: 18),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Bottom bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              children: [
                if (hasCritical)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.emergency, color: AppColors.error, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'You selected critical symptoms. If you are having a heart attack, call emergency services NOW.',
                              style: AppFonts.bodySmall.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _selected.isEmpty ? null : _proceed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selected.isEmpty ? AppColors.buttonDisabled : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      'proceed_to_upload'.tr,
                      style: AppFonts.labelLarge.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}