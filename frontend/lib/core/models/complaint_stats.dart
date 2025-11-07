class ComplaintStats {
  final int total;
  final int open;

  ComplaintStats({required this.total, required this.open});

  factory ComplaintStats.fromJson(Map<String, dynamic> json) {
    return ComplaintStats(total: json['total'] ?? 0, open: json['open'] ?? 0);
  }
}
