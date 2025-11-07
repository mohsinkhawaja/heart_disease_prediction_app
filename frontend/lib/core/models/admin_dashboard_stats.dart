import 'user_stats.dart';
import 'ecg_stats.dart';
import 'complaint_stats.dart';
import 'feedback_stats.dart';

class AdminDashboardStats {
  final UserStats users;
  final EcgStats ecgRecords;
  final ComplaintStats complaints;
  final FeedbackStats feedback;

  AdminDashboardStats({
    required this.users,
    required this.ecgRecords,
    required this.complaints,
    required this.feedback,
  });

  factory AdminDashboardStats.fromJson(Map<String, dynamic> json) {
    return AdminDashboardStats(
      users: UserStats.fromJson(json['users'] ?? {}),
      ecgRecords: EcgStats.fromJson(json['ecg_records'] ?? {}),
      complaints: ComplaintStats.fromJson(json['complaints'] ?? {}),
      feedback: FeedbackStats.fromJson(json['feedback'] ?? {}),
    );
  }
}
