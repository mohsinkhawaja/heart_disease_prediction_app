class DoctorDocument {
  final int id;
  final int doctorId;
  final String documentType;
  final String documentName;
  final String filePath;
  final int fileSize;
  final String mimeType;
  final String verificationStatus;
  final String? verificationNotes;
  final int? verifiedBy;
  final DateTime? verifiedAt;
  final bool isPrimary;
  final DateTime uploadedAt;
  final DateTime updatedAt;

  DoctorDocument({
    required this.id,
    required this.doctorId,
    required this.documentType,
    required this.documentName,
    required this.filePath,
    required this.fileSize,
    required this.mimeType,
    required this.verificationStatus,
    this.verificationNotes,
    this.verifiedBy,
    this.verifiedAt,
    required this.isPrimary,
    required this.uploadedAt,
    required this.updatedAt,
  });

  factory DoctorDocument.fromJson(Map<String, dynamic> json) {
    return DoctorDocument(
      id: json['id'],
      doctorId: json['doctor_id'],
      documentType: json['document_type'],
      documentName: json['document_name'],
      filePath: json['file_path'],
      fileSize: json['file_size'],
      mimeType: json['mime_type'],
      verificationStatus: json['verification_status'],
      verificationNotes: json['verification_notes'],
      verifiedBy: json['verified_by'],
      verifiedAt:
          json['verified_at'] != null
              ? DateTime.parse(json['verified_at'])
              : null,
      isPrimary: json['is_primary'] ?? false,
      uploadedAt: DateTime.parse(json['uploaded_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctor_id': doctorId,
      'document_type': documentType,
      'document_name': documentName,
      'file_path': filePath,
      'file_size': fileSize,
      'mime_type': mimeType,
      'verification_status': verificationStatus,
      'verification_notes': verificationNotes,
      'verified_by': verifiedBy,
      'verified_at': verifiedAt?.toIso8601String(),
      'is_primary': isPrimary,
      'uploaded_at': uploadedAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper getters
  bool get isPending => verificationStatus == 'pending';
  bool get isApproved => verificationStatus == 'approved';
  bool get isRejected => verificationStatus == 'rejected';
  bool get isUnderReview => verificationStatus == 'under_review';

  String get statusDisplayText {
    switch (verificationStatus) {
      case 'pending':
        return 'Pending Review';
      case 'under_review':
        return 'Under Review';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return verificationStatus;
    }
  }

  String get fileNameDisplay {
    return documentName.replaceAll('_', ' ');
  }

  String get fileSizeDisplay {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  DoctorDocument copyWith({
    int? id,
    int? doctorId,
    String? documentType,
    String? documentName,
    String? filePath,
    int? fileSize,
    String? mimeType,
    String? verificationStatus,
    String? verificationNotes,
    int? verifiedBy,
    DateTime? verifiedAt,
    bool? isPrimary,
    DateTime? uploadedAt,
    DateTime? updatedAt,
  }) {
    return DoctorDocument(
      id: id ?? this.id,
      doctorId: doctorId ?? this.doctorId,
      documentType: documentType ?? this.documentType,
      documentName: documentName ?? this.documentName,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      mimeType: mimeType ?? this.mimeType,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationNotes: verificationNotes ?? this.verificationNotes,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      isPrimary: isPrimary ?? this.isPrimary,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
