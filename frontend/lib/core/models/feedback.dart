class Feedback {
  final int id;
  final int reviewerId;
  final int? revieweeId;
  final String feedbackType;
  final double rating;
  final String? title;
  final String? reviewText;
  final String? serviceCategory;
  final DateTime? consultationDate;
  final bool isApproved;
  final bool isAnonymous;
  final int? moderatedBy;
  final String? moderationNotes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Feedback({
    required this.id,
    required this.reviewerId,
    this.revieweeId,
    required this.feedbackType,
    required this.rating,
    this.title,
    this.reviewText,
    this.serviceCategory,
    this.consultationDate,
    required this.isApproved,
    required this.isAnonymous,
    this.moderatedBy,
    this.moderationNotes,
    required this.createdAt,
    this.updatedAt,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) {
    return Feedback(
      id: json['id'] ?? 0,
      reviewerId: json['reviewer_id'] ?? 0,
      revieweeId: json['reviewee_id'],
      feedbackType: json['feedback_type'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      title: json['title'],
      reviewText: json['review_text'],
      serviceCategory: json['service_category'],
      consultationDate: json['consultation_date'] != null
          ? DateTime.parse(json['consultation_date'])
          : null,
      isApproved: json['is_approved'] ?? true,
      isAnonymous: json['is_anonymous'] ?? false,
      moderatedBy: json['moderated_by'],
      moderationNotes: json['moderation_notes'],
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
      'reviewer_id': reviewerId,
      'reviewee_id': revieweeId,
      'feedback_type': feedbackType,
      'rating': rating,
      'title': title,
      'review_text': reviewText,
      'service_category': serviceCategory,
      'consultation_date': consultationDate?.toIso8601String(),
      'is_approved': isApproved,
      'is_anonymous': isAnonymous,
      'moderated_by': moderatedBy,
      'moderation_notes': moderationNotes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Feedback copyWith({
    int? id,
    int? reviewerId,
    int? revieweeId,
    String? feedbackType,
    double? rating,
    String? title,
    String? reviewText,
    String? serviceCategory,
    DateTime? consultationDate,
    bool? isApproved,
    bool? isAnonymous,
    int? moderatedBy,
    String? moderationNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Feedback(
      id: id ?? this.id,
      reviewerId: reviewerId ?? this.reviewerId,
      revieweeId: revieweeId ?? this.revieweeId,
      feedbackType: feedbackType ?? this.feedbackType,
      rating: rating ?? this.rating,
      title: title ?? this.title,
      reviewText: reviewText ?? this.reviewText,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      consultationDate: consultationDate ?? this.consultationDate,
      isApproved: isApproved ?? this.isApproved,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      moderatedBy: moderatedBy ?? this.moderatedBy,
      moderationNotes: moderationNotes ?? this.moderationNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get ratingStars {
    final fullStars = rating.floor();
    final hasHalfStar = (rating - fullStars) >= 0.5;
    final emptyStars = 5 - fullStars - (hasHalfStar ? 1 : 0);

    return '★' * fullStars +
        (hasHalfStar ? '☆' : '') +
        '☆' * emptyStars;
  }

  bool get isPositive => rating >= 4.0;

  bool get isNegative => rating <= 2.0;

  String get feedbackTypeDisplay {
    switch (feedbackType) {
      case 'doctor':
        return 'Doctor Review';
      case 'app':
        return 'App Experience';
      case 'service':
        return 'Service Quality';
      default:
        return 'Feedback';
    }
  }

  String get serviceCategoryDisplay {
    switch (serviceCategory) {
      case 'consultation':
        return 'Consultation';
      case 'diagnosis':
        return 'Diagnosis';
      case 'app_experience':
        return 'App Experience';
      default:
        return serviceCategory ?? 'General';
    }
  }

  String get ratingDescription {
    if (rating >= 4.5) return 'Excellent';
    if (rating >= 3.5) return 'Good';
    if (rating >= 2.5) return 'Average';
    if (rating >= 1.5) return 'Poor';
    return 'Very Poor';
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

  static List<String> get feedbackTypes => [
        'doctor',
        'app',
        'service',
      ];

  static List<String> get serviceCategories => [
        'consultation',
        'diagnosis',
        'app_experience',
      ];

  static List<double> get ratingOptions => [1.0, 2.0, 3.0, 4.0, 5.0];

  @override
  String toString() {
    return 'Feedback(id: $id, rating: $rating, type: $feedbackType)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Feedback && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
