// frontend/lib/core/models/user_stats.dart

class UserStats {
  final int total;
  final int patients;
  final int doctors;
  final int pendingDoctors;
  final String? trendPatients;
  final String? trendDoctors;

  UserStats({
    required this.total,
    required this.patients,
    required this.doctors,
    required this.pendingDoctors,
    this.trendPatients,
    this.trendDoctors,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      total: json['total'] ?? 0,
      patients: json['patients'] ?? 0,
      doctors: json['doctors'] ?? 0,
      pendingDoctors: json['pending_doctors'] ?? 0,
      trendPatients: json['trend_patients'],
      trendDoctors: json['trend_doctors'],
    );
  }
}
