class EnhancedResult {
  final String prediction;
  final double confidence;
  final List<double> rawOutput;
  final int topIndex;
  final Map<String, dynamic> details;
  final bool urgent;
  final double processingMs;

  EnhancedResult({
    required this.prediction,
    required this.confidence,
    required this.rawOutput,
    required this.topIndex,
    required this.details,
    required this.urgent,
    required this.processingMs,
  });

  factory EnhancedResult.fromRecordJson(Map<String, dynamic> json) {
    final details = (json['analysis_details'] ?? {}) as Map<String, dynamic>;
    final raw = List<double>.from(details['raw_output'] ?? []);
    final top = (details['top_index'] ?? 0) as int;
    return EnhancedResult(
      prediction: json['ai_prediction'] ?? 'Unknown',
      confidence: (json['confidence_score'] ?? 0.0).toDouble(),
      rawOutput: raw,
      topIndex: top,
      details: {
        'model': details['model'],
        'input_shape': details['input_shape'],
        'extra': details,
      },
      urgent:
          json['requires_immediate_attention'] == true ||
          json['priority_level'] == 'urgent',
      processingMs: ((json['processing_time'] ?? 0.0) * 1000).toDouble(),
    );
  }
}
