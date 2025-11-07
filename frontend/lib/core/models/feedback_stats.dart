class FeedbackStats {
  final int total;
  final int pendingModeration;

  FeedbackStats({required this.total, required this.pendingModeration});

  factory FeedbackStats.fromJson(Map<String, dynamic> json) {
    return FeedbackStats(
      total: json['total'] ?? 0,
      pendingModeration: json['pending_moderation'] ?? 0,
    );
  }
}
