class HeartRateResult {
  final double bpm;
  final double? hrvMs;
  final String rhythmStatus;
  final bool isIrregular;
  final DateTime measuredAt;

  const HeartRateResult({
    required this.bpm,
    this.hrvMs,
    required this.rhythmStatus,
    required this.isIrregular,
    required this.measuredAt,
  });

  String get bpmDisplay => '${bpm.round()}';

  String get rhythmLabel {
    switch (rhythmStatus) {
      case 'bradycardia':
        return 'Low Heart Rate';
      case 'tachycardia':
        return 'High Heart Rate';
      case 'irregular':
        return 'Irregular Rhythm';
      default:
        return 'Normal Rhythm';
    }
  }

  String get advice {
    switch (rhythmStatus) {
      case 'bradycardia':
        return 'Your heart rate is below normal (< 60 BPM). This may be normal for athletes. Consult a doctor if you feel dizzy or fatigued.';
      case 'tachycardia':
        return 'Your heart rate is above normal (> 100 BPM). Rest and try again. If it persists, consult a doctor.';
      case 'irregular':
        return 'An irregular rhythm was detected. This may warrant an ECG. Consider uploading an ECG for a more detailed analysis.';
      default:
        return 'Your heart rate and rhythm appear normal. Keep up the healthy lifestyle!';
    }
  }

  factory HeartRateResult.fromJson(Map<String, dynamic> json) {
    return HeartRateResult(
      bpm: (json['bpm'] as num).toDouble(),
      hrvMs: json['hrv_ms'] != null ? (json['hrv_ms'] as num).toDouble() : null,
      rhythmStatus: json['rhythm_status'] ?? 'normal',
      isIrregular: json['is_irregular'] ?? false,
      measuredAt: json['measured_at'] != null
          ? DateTime.parse(json['measured_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'bpm': bpm,
        'hrv_ms': hrvMs,
        'rhythm_status': rhythmStatus,
        'is_irregular': isIrregular,
      };
}