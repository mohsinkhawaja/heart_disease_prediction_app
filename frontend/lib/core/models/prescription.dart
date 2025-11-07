class Medication {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;
  final String? instructions;

  Medication({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
    this.instructions,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      name: json['name'] ?? '',
      dosage: json['dosage'] ?? '',
      frequency: json['frequency'] ?? '',
      duration: json['duration'] ?? '',
      instructions: json['instructions'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'instructions': instructions,
    };
  }

  @override
  String toString() {
    return '$name - $dosage, $frequency for $duration';
  }
}

class Prescription {
  final int id;
  final int patientId;
  final int doctorId;
  final int? ecgRecordId;
  final String diagnosis;
  final List<Medication> medications;
  final String? instructions;
  final DateTime? followUpDate;
  final String? lifestyleRecommendations;
  final String? dietaryRestrictions;
  final String? exerciseGuidelines;
  final String? doctorNotes;
  final String? emergencyInstructions;
  final String status;
  final DateTime? validUntil;
  final String? signaturePath;
  final bool isSigned;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Prescription({
    required this.id,
    required this.patientId,
    required this.doctorId,
    this.ecgRecordId,
    required this.diagnosis,
    required this.medications,
    this.instructions,
    this.followUpDate,
    this.lifestyleRecommendations,
    this.dietaryRestrictions,
    this.exerciseGuidelines,
    this.doctorNotes,
    this.emergencyInstructions,
    required this.status,
    this.validUntil,
    this.signaturePath,
    required this.isSigned,
    required this.createdAt,
    this.updatedAt,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    List<Medication> medications = [];
    
    if (json['medications'] != null) {
      final medicationsJson = json['medications'] as List;
      medications = medicationsJson
          .map((med) => Medication.fromJson(med as Map<String, dynamic>))
          .toList();
    }

    return Prescription(
      id: json['id'] ?? 0,
      patientId: json['patient_id'] ?? 0,
      doctorId: json['doctor_id'] ?? 0,
      ecgRecordId: json['ecg_record_id'],
      diagnosis: json['diagnosis'] ?? '',
      medications: medications,
      instructions: json['instructions'],
      followUpDate: json['follow_up_date'] != null
          ? DateTime.parse(json['follow_up_date'])
          : null,
      lifestyleRecommendations: json['lifestyle_recommendations'],
      dietaryRestrictions: json['dietary_restrictions'],
      exerciseGuidelines: json['exercise_guidelines'],
      doctorNotes: json['doctor_notes'],
      emergencyInstructions: json['emergency_instructions'],
      status: json['status'] ?? 'active',
      validUntil: json['valid_until'] != null
          ? DateTime.parse(json['valid_until'])
          : null,
      signaturePath: json['signature_path'],
      isSigned: json['is_signed'] ?? false,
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
      'patient_id': patientId,
      'doctor_id': doctorId,
      'ecg_record_id': ecgRecordId,
      'diagnosis': diagnosis,
      'medications': medications.map((med) => med.toJson()).toList(),
      'instructions': instructions,
      'follow_up_date': followUpDate?.toIso8601String(),
      'lifestyle_recommendations': lifestyleRecommendations,
      'dietary_restrictions': dietaryRestrictions,
      'exercise_guidelines': exerciseGuidelines,
      'doctor_notes': doctorNotes,
      'emergency_instructions': emergencyInstructions,
      'status': status,
      'valid_until': validUntil?.toIso8601String(),
      'signature_path': signaturePath,
      'is_signed': isSigned,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Prescription copyWith({
    int? id,
    int? patientId,
    int? doctorId,
    int? ecgRecordId,
    String? diagnosis,
    List<Medication>? medications,
    String? instructions,
    DateTime? followUpDate,
    String? lifestyleRecommendations,
    String? dietaryRestrictions,
    String? exerciseGuidelines,
    String? doctorNotes,
    String? emergencyInstructions,
    String? status,
    DateTime? validUntil,
    String? signaturePath,
    bool? isSigned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Prescription(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      ecgRecordId: ecgRecordId ?? this.ecgRecordId,
      diagnosis: diagnosis ?? this.diagnosis,
      medications: medications ?? this.medications,
      instructions: instructions ?? this.instructions,
      followUpDate: followUpDate ?? this.followUpDate,
      lifestyleRecommendations: lifestyleRecommendations ?? this.lifestyleRecommendations,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
      exerciseGuidelines: exerciseGuidelines ?? this.exerciseGuidelines,
      doctorNotes: doctorNotes ?? this.doctorNotes,
      emergencyInstructions: emergencyInstructions ?? this.emergencyInstructions,
      status: status ?? this.status,
      validUntil: validUntil ?? this.validUntil,
      signaturePath: signaturePath ?? this.signaturePath,
      isSigned: isSigned ?? this.isSigned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isValid {
    if (validUntil != null) {
      return DateTime.now().isBefore(validUntil!);
    }
    return status == 'active';
  }

  bool get isActive => status == 'active';

  bool get isCompleted => status == 'completed';

  bool get isCancelled => status == 'cancelled';

  String get statusDisplay {
    switch (status) {
      case 'active':
        return 'Active';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  String get medicationSummary {
    if (medications.isEmpty) return 'No medications prescribed';
    
    if (medications.length == 1) {
      return medications.first.name;
    } else {
      return '${medications.first.name} and ${medications.length - 1} more';
    }
  }

  List<String> get medicationNames {
    return medications.map((med) => med.name).toList();
  }

  bool get hasFollowUp => followUpDate != null;

  bool get isFollowUpDue {
    if (followUpDate == null) return false;
    return DateTime.now().isAfter(followUpDate!);
  }

  int get daysUntilFollowUp {
    if (followUpDate == null) return -1;
    return followUpDate!.difference(DateTime.now()).inDays;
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

  static List<String> get statuses => [
        'active',
        'completed',
        'cancelled',
      ];

  @override
  String toString() {
    return 'Prescription(id: $id, patientId: $patientId, doctorId: $doctorId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Prescription && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
