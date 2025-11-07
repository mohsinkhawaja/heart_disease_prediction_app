class ECGRecord {
  final int id;
  final int patientId;
  final String originalFilename;
  final String filePath;
  final int? fileSize;
  final DateTime uploadTimestamp;
  
  // ML Analysis Results
  final String? aiPrediction;
  final double? confidenceScore;
  final Map<String, dynamic>? analysisDetails;
  final double? processingTime;
  
  // Doctor Review
  final int? reviewedById;
  final String? doctorDiagnosis;
  final String? doctorComments;
  final String? doctorRecommendations;
  final DateTime? reviewTimestamp;
  final bool isReviewed;
  
  // Report Status
  final String reportStatus;
  final String? reportPath;
  
  // Clinical Information
  final String? symptoms;
  final Map<String, dynamic>? vitalSigns;
  final String? patientNotes;
  
  // Priority and Urgency
  final String priorityLevel;
  final bool requiresImmediateAttention;
  
  // Timestamps
  final DateTime createdAt;
  final DateTime? updatedAt;

  ECGRecord({
    required this.id,
    required this.patientId,
    required this.originalFilename,
    required this.filePath,
    this.fileSize,
    required this.uploadTimestamp,
    this.aiPrediction,
    this.confidenceScore,
    this.analysisDetails,
    this.processingTime,
    this.reviewedById,
    this.doctorDiagnosis,
    this.doctorComments,
    this.doctorRecommendations,
    this.reviewTimestamp,
    required this.isReviewed,
    required this.reportStatus,
    this.reportPath,
    this.symptoms,
    this.vitalSigns,
    this.patientNotes,
    required this.priorityLevel,
    required this.requiresImmediateAttention,
    required this.createdAt,
    this.updatedAt,
  });

  factory ECGRecord.fromJson(Map<String, dynamic> json) {
    return ECGRecord(
      id: json['id'] ?? 0,
      patientId: json['patient_id'] ?? 0,
      originalFilename: json['original_filename'] ?? '',
      filePath: json['file_path'] ?? '',
      fileSize: json['file_size'],
      uploadTimestamp: json['upload_timestamp'] != null 
          ? DateTime.parse(json['upload_timestamp']) 
          : DateTime.now(),
      aiPrediction: json['ai_prediction'],
      confidenceScore: json['confidence_score']?.toDouble(),
      analysisDetails: json['analysis_details'],
      processingTime: json['processing_time']?.toDouble(),
      reviewedById: json['reviewed_by_id'],
      doctorDiagnosis: json['doctor_diagnosis'],
      doctorComments: json['doctor_comments'],
      doctorRecommendations: json['doctor_recommendations'],
      reviewTimestamp: json['review_timestamp'] != null 
          ? DateTime.parse(json['review_timestamp']) 
          : null,
      isReviewed: json['is_reviewed'] ?? false,
      reportStatus: json['report_status'] ?? 'pending',
      reportPath: json['report_path'],
      symptoms: json['symptoms'],
      vitalSigns: json['vital_signs'],
      patientNotes: json['patient_notes'],
      priorityLevel: json['priority_level'] ?? 'normal',
      requiresImmediateAttention: json['requires_immediate_attention'] ?? false,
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
      'original_filename': originalFilename,
      'file_path': filePath,
      'file_size': fileSize,
      'upload_timestamp': uploadTimestamp.toIso8601String(),
      'ai_prediction': aiPrediction,
      'confidence_score': confidenceScore,
      'analysis_details': analysisDetails,
      'processing_time': processingTime,
      'reviewed_by_id': reviewedById,
      'doctor_diagnosis': doctorDiagnosis,
      'doctor_comments': doctorComments,
      'doctor_recommendations': doctorRecommendations,
      'review_timestamp': reviewTimestamp?.toIso8601String(),
      'is_reviewed': isReviewed,
      'report_status': reportStatus,
      'report_path': reportPath,
      'symptoms': symptoms,
      'vital_signs': vitalSigns,
      'patient_notes': patientNotes,
      'priority_level': priorityLevel,
      'requires_immediate_attention': requiresImmediateAttention,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  ECGRecord copyWith({
    int? id,
    int? patientId,
    String? originalFilename,
    String? filePath,
    int? fileSize,
    DateTime? uploadTimestamp,
    String? aiPrediction,
    double? confidenceScore,
    Map<String, dynamic>? analysisDetails,
    double? processingTime,
    int? reviewedById,
    String? doctorDiagnosis,
    String? doctorComments,
    String? doctorRecommendations,
    DateTime? reviewTimestamp,
    bool? isReviewed,
    String? reportStatus,
    String? reportPath,
    String? symptoms,
    Map<String, dynamic>? vitalSigns,
    String? patientNotes,
    String? priorityLevel,
    bool? requiresImmediateAttention,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ECGRecord(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      originalFilename: originalFilename ?? this.originalFilename,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      uploadTimestamp: uploadTimestamp ?? this.uploadTimestamp,
      aiPrediction: aiPrediction ?? this.aiPrediction,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      analysisDetails: analysisDetails ?? this.analysisDetails,
      processingTime: processingTime ?? this.processingTime,
      reviewedById: reviewedById ?? this.reviewedById,
      doctorDiagnosis: doctorDiagnosis ?? this.doctorDiagnosis,
      doctorComments: doctorComments ?? this.doctorComments,
      doctorRecommendations: doctorRecommendations ?? this.doctorRecommendations,
      reviewTimestamp: reviewTimestamp ?? this.reviewTimestamp,
      isReviewed: isReviewed ?? this.isReviewed,
      reportStatus: reportStatus ?? this.reportStatus,
      reportPath: reportPath ?? this.reportPath,
      symptoms: symptoms ?? this.symptoms,
      vitalSigns: vitalSigns ?? this.vitalSigns,
      patientNotes: patientNotes ?? this.patientNotes,
      priorityLevel: priorityLevel ?? this.priorityLevel,
      requiresImmediateAttention: requiresImmediateAttention ?? this.requiresImmediateAttention,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isAbnormal => aiPrediction != null && aiPrediction!.toLowerCase().contains('abnormal');
  
  bool get needsDoctorReview => !isReviewed || isAbnormal || requiresImmediateAttention;
  
  String get analysisSummary {
    if (isReviewed && doctorDiagnosis != null) {
      return doctorDiagnosis!;
    } else if (aiPrediction != null) {
      final confidence = confidenceScore != null ? ' (${(confidenceScore! * 100).toStringAsFixed(1)}%)' : '';
      return 'AI Analysis: $aiPrediction$confidence';
    } else {
      return 'Analysis pending';
    }
  }

  String get priorityDisplay {
    switch (priorityLevel) {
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
    switch (reportStatus) {
      case 'pending':
        return 'Pending';
      case 'reviewed':
        return 'Reviewed';
      case 'final':
        return 'Final';
      default:
        return 'Unknown';
    }
  }

  double get riskScore {
    double risk = 0.0;
    
    if (confidenceScore != null) {
      if (isAbnormal) {
        risk += confidenceScore! * 100;
      } else {
        risk += (1 - confidenceScore!) * 50;
      }
    }
    
    if (requiresImmediateAttention) {
      risk += 50;
    }
    
    switch (priorityLevel) {
      case 'urgent':
        risk += 30;
        break;
      case 'high':
        risk += 20;
        break;
      case 'normal':
        risk += 10;
        break;
      case 'low':
        risk += 0;
        break;
    }
    
    return risk.clamp(0.0, 100.0);
  }

  String get riskLevel {
    final risk = riskScore;
    if (risk >= 80) return 'Critical';
    if (risk >= 60) return 'High';
    if (risk >= 40) return 'Moderate';
    if (risk >= 20) return 'Low';
    return 'Minimal';
  }

  List<String> get topPredictions {
    if (analysisDetails == null || analysisDetails!['top_predictions'] == null) {
      return [];
    }
    
    final predictions = analysisDetails!['top_predictions'] as List;
    return predictions.map((p) => p['condition'].toString()).toList();
  }

  @override
  String toString() {
    return 'ECGRecord(id: $id, patientId: $patientId, status: $reportStatus)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ECGRecord && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
