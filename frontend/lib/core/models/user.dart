class User {
  final int id;
  final String email;
  final String fullName;
  final String? phone;
  final String userType;
  final bool isActive;
  final bool isApproved;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final String? password;

  // Google OAuth fields
  final String? googleId;
  final String? profilePictureUrl;
  final String? authProvider;

  // Notification / privacy preferences
  final bool notificationsEnabled;
  final bool emailNotificationsEnabled;
  final String profileVisibility;

  // Patient-specific fields
  final int? age;
  final String? gender;
  final String? medicalHistory;
  final String? emergencyContact;
  final String? bloodType;

  // Doctor-specific fields
  final String? specialization;
  final String? licenseNumber;
  final int? yearsExperience;
  final String? education;
  final String? credentialsPath;
  final double? consultationFee;
  final double? rating;
  final int? totalRatings;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    required this.userType,
    required this.isActive,
    required this.isApproved,
    required this.isVerified,
    required this.createdAt,
    this.lastLogin,
    this.password,
    this.googleId,
    this.profilePictureUrl,
    this.authProvider,
    this.age,
    this.gender,
    this.medicalHistory,
    this.emergencyContact,
    this.bloodType,
    this.specialization,
    this.licenseNumber,
    this.yearsExperience,
    this.education,
    this.credentialsPath,
    this.consultationFee,
    this.rating,
    this.totalRatings,
    this.notificationsEnabled = true,
    this.emailNotificationsEnabled = true,
    this.profileVisibility = 'standard',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      phone: json['phone'],
      userType: json['user_type'] ?? '',
      isActive: json['is_active'] ?? false,
      isApproved: json['is_approved'] ?? false,
      isVerified: json['is_verified'] ?? false,
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : DateTime.now(),
      lastLogin:
          json['last_login'] != null
              ? DateTime.parse(json['last_login'])
              : null,
      password: json['password'],
      googleId: json['google_id'],
      profilePictureUrl: json['profile_picture_url'],
      authProvider: json['auth_provider'],
      age: json['age'],
      gender: json['gender'],
      medicalHistory: json['medical_history'],
      emergencyContact: json['emergency_contact'],
      bloodType: json['blood_type'],
      specialization: json['specialization'],
      licenseNumber: json['license_number'],
      yearsExperience: json['years_experience'],
      education: json['education'],
      credentialsPath: json['credentials_path'],
      consultationFee: json['consultation_fee']?.toDouble(),
      rating: json['rating']?.toDouble(),
      totalRatings: json['total_ratings'],
      notificationsEnabled: json['notifications_enabled'] ?? true,
      emailNotificationsEnabled: json['email_notifications_enabled'] ?? true,
      profileVisibility: json['profile_visibility'] ?? 'standard',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'user_type': userType,
      'is_active': isActive,
      'is_approved': isApproved,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
      'google_id': googleId,
      'profile_picture_url': profilePictureUrl,
      'auth_provider': authProvider,
      'age': age,
      'gender': gender,
      'medical_history': medicalHistory,
      'emergency_contact': emergencyContact,
      'blood_type': bloodType,
      'specialization': specialization,
      'license_number': licenseNumber,
      'years_experience': yearsExperience,
      'education': education,
      'credentials_path': credentialsPath,
      'consultation_fee': consultationFee,
      'rating': rating,
      'total_ratings': totalRatings,
      'notifications_enabled': notificationsEnabled,
      'email_notifications_enabled': emailNotificationsEnabled,
      'profile_visibility': profileVisibility,
    };
  }

  User copyWith({
    int? id,
    String? email,
    String? fullName,
    String? phone,
    String? userType,
    bool? isActive,
    bool? isApproved,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? lastLogin,
    String? password,
    String? googleId,
    String? profilePictureUrl,
    String? authProvider,
    int? age,
    String? gender,
    String? medicalHistory,
    String? emergencyContact,
    String? bloodType,
    String? specialization,
    String? licenseNumber,
    int? yearsExperience,
    String? education,
    String? credentialsPath,
    double? consultationFee,
    double? rating,
    int? totalRatings,
    bool? notificationsEnabled,
    bool? emailNotificationsEnabled,
    String? profileVisibility,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      isActive: isActive ?? this.isActive,
      isApproved: isApproved ?? this.isApproved,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      password: password ?? this.password,
      googleId: googleId ?? this.googleId,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      authProvider: authProvider ?? this.authProvider,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      bloodType: bloodType ?? this.bloodType,
      specialization: specialization ?? this.specialization,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      yearsExperience: yearsExperience ?? this.yearsExperience,
      education: education ?? this.education,
      credentialsPath: credentialsPath ?? this.credentialsPath,
      consultationFee: consultationFee ?? this.consultationFee,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      emailNotificationsEnabled:
          emailNotificationsEnabled ?? this.emailNotificationsEnabled,
      profileVisibility: profileVisibility ?? this.profileVisibility,
    );
  }

  // Convenience getters
  bool get isPatient => userType.toLowerCase() == 'patient';
  bool get isDoctor => userType.toLowerCase() == 'doctor';
  bool get isAdmin => userType.toLowerCase() == 'admin';

  String get displayName {
    if (isDoctor && specialization != null) {
      return 'Dr. $fullName ($specialization)';
    }
    return fullName;
  }

  String get initials {
    final names = fullName.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (names.isNotEmpty) {
      return names[0][0].toUpperCase();
    }
    return 'U';
  }

  String get roleDisplay {
    switch (userType.toLowerCase()) {
      case 'patient':
        return 'Patient';
      case 'doctor':
        return 'Doctor';
      case 'admin':
        return 'Administrator';
      default:
        return 'User';
    }
  }

  String get statusDisplay {
    if (!isActive) return 'Inactive';
    if (isDoctor && !isApproved) return 'Pending Approval';
    if (!isVerified) return 'Unverified';
    return 'Active';
  }

  // Security: Check if user can access specific features
  bool canAccessPatientFeatures() => isPatient && isActive && isVerified;
  bool canAccessDoctorFeatures() =>
      isDoctor && isActive && isApproved && isVerified;
  bool canAccessAdminFeatures() => isAdmin && isActive && isVerified;

  // Healthcare specific getters
  String get ageDisplay => age != null ? '$age years' : 'Not specified';
  String get experienceDisplay =>
      yearsExperience != null ? '$yearsExperience years' : 'Not specified';
  String get ratingDisplay =>
      rating != null
          ? '${rating!.toStringAsFixed(1)}/5.0 ($totalRatings reviews)'
          : 'No ratings yet';

  // ADD THIS GETTER FOR LAST LOGIN DISPLAY
  String get lastLoginDisplay {
    if (lastLogin == null) return 'Never logged in';
    final now = DateTime.now();
    final difference = now.difference(lastLogin!);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return lastLogin!.toLocal().toString().split('.')[0];
    }
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, fullName: $fullName, userType: $userType)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
