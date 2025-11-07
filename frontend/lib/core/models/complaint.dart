class Complaint {
  final int id;
  final int complainantId;
  final String subject;
  final String description;
  final String category;
  final String priority;
  final int? complainedAboutId;
  final String status;
  final String? adminResponse;
  final int? resolvedBy;
  final DateTime? resolutionTimestamp;
  final String? contactEmail;
  final String? contactPhone;
  final String? attachmentPath;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Complaint({
    required this.id,
    required this.complainantId,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    this.complainedAboutId,
    required this.status,
    this.adminResponse,
    this.resolvedBy,
    this.resolutionTimestamp,
    this.contactEmail,
    this.contactPhone,
    this.attachmentPath,
    required this.createdAt,
    this.updatedAt,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'] ?? 0,
      complainantId: json['complainant_id'] ?? 0,
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      priority: json['priority'] ?? 'normal',
      complainedAboutId: json['complained_about_id'],
      status: json['status'] ?? 'open',
      adminResponse: json['admin_response'],
      resolvedBy: json['resolved_by'],
      resolutionTimestamp: json['resolution_timestamp'] != null
          ? DateTime.parse(json['resolution_timestamp'])
          : null,
      contactEmail: json['contact_email'],
      contactPhone: json['contact_phone'],
      attachmentPath: json['attachment_path'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'complainant_id': complainantId,
      'subject': subject,
      'description': description,
      'category': category,
      'priority': priority,
      'complained_about_id': complainedAboutId,
      'status': status,
      'admin_response': adminResponse,
      'resolved_by': resolvedBy,
      'resolution_timestamp': resolutionTimestamp?.toIso8601String(),
      'contact_email': contactEmail,
      'contact_phone': contactPhone,
      'attachment_path': attachmentPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Complaint copyWith({
    int? id,
    int? complainantId,
    String? subject,
    String? description,
    String? category,
    String? priority,
    int? complainedAboutId,
    String? status,
    String? adminResponse,
    int? resolvedBy,
    DateTime? resolutionTimestamp,
    String? contactEmail,
    String? contactPhone,
    String? attachmentPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Complaint(
      id: id ?? this.id,
      complainantId: complainantId ?? this.complainantId,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      complainedAboutId: complainedAboutId ?? this.complainedAboutId,
      status: status ?? this.status,
      adminResponse: adminResponse ?? this.adminResponse,
      resolvedBy: resolvedBy ?? this.resolvedBy,
      resolutionTimestamp: resolutionTimestamp ?? this.resolutionTimestamp,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isResolved => status == 'resolved' || status == 'closed';

  bool get isOpen => status == 'open';

  bool get isInProgress => status == 'in_progress';

  String get priorityDisplay {
    switch (priority) {
      case 'low':
        return 'Low';
      case 'normal':
        return 'Normal';
      case 'high':
        return 'High';
      case 'urgent':
        return 'Urgent';
      default:
        return 'Normal';
    }
  }

  String get statusDisplay {
    switch (status) {
      case 'open':
        return 'Open';
      case 'in_progress':
        return 'In Progress';
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      default:
        return 'Unknown';
    }
  }

  String get categoryDisplay {
    switch (category) {
      case 'technical':
        return 'Technical';
      case 'service':
        return 'Service';
      case 'doctor':
        return 'Doctor';
      case 'billing':
        return 'Billing';
      case 'other':
        return 'Other';
      default:
        return 'Other';
    }
  }

  int get daysOpen {
    final endDate = isResolved && resolutionTimestamp != null
        ? resolutionTimestamp!
        : DateTime.now();
    return endDate.difference(createdAt).inDays;
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} year${(difference.inDays / 365).floor() == 1 ? '' : 's'} ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} month${(difference.inDays / 30).floor() == 1 ? '' : 's'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  static List<String> get categories => [
        'technical',
        'service',
        'doctor',
        'billing',
        'other',
      ];

  static List<String> get priorities => [
        'low',
        'normal',
        'high',
        'urgent',
      ];

  static List<String> get statuses => [
        'open',
        'in_progress',
        'resolved',
        'closed',
      ];

  @override
  String toString() {
    return 'Complaint(id: $id, subject: $subject, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Complaint && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
