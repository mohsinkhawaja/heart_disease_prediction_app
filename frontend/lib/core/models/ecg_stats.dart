// frontend/lib/core/models/ecg_stats.dart

class EcgStats {
  final int total;
  final int pendingReviews;
  final int urgentCases;
  final String? trendReports;

  EcgStats({
    required this.total,
    required this.pendingReviews,
    required this.urgentCases,
    this.trendReports,
  });

  factory EcgStats.fromJson(Map<String, dynamic> json) {
    return EcgStats(
      total: json['total'] ?? 0,
      pendingReviews: json['pending_reviews'] ?? 0,
      urgentCases: json['urgent_cases'] ?? 0,
      trendReports: json['trend_reports'],
    );
  }
}
