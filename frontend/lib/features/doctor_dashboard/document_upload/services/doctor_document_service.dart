import 'package:flutter/material.dart';
import 'package:frontend/core/models/doctor_document.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/logger_service.dart';
import 'package:frontend/core/utils/app_utils.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class DoctorDocumentService extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final LoggerService _logger = Get.find<LoggerService>();

  final RxList<DoctorDocument> documents = <DoctorDocument>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isUploading = false.obs;

  final List<String> allowedDocumentTypes = [
    'Medical License',
    'Medical Degree',
    'Specialty Certificate',
    'Hospital Affiliation',
    'Professional ID',
    'Insurance Certificate',
    'Other Certificate',
  ];

  final List<String> allowedFileExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'doc',
    'docx',
  ];

  @override
  void onInit() {
    super.onInit();
    fetchDocuments();
  }

  Future<void> fetchDocuments() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getDoctorDocuments();
      documents.value =
          response.map((doc) => DoctorDocument.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error fetching documents: $e');
      AppUtils.showError('Failed to load documents');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadDocument() async {
    try {
      // Show document type selection
      final documentType = await _showDocumentTypeDialog();
      if (documentType == null) return;

      // Pick file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedFileExtensions,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      final file = File(result.files.single.path!);
      final fileSize = await file.length();

      // Validate file size (10MB limit)
      if (fileSize > 10 * 1024 * 1024) {
        AppUtils.showError('File size must be less than 10MB');
        return;
      }

      isUploading.value = true;
      AppUtils.showLoading(message: 'Uploading document...');

      final response = await _apiService.uploadDoctorDocument(
        file: file,
        documentType: documentType,
        isPrimary: documents.isEmpty, // First document is primary
      );

      final newDocument = DoctorDocument.fromJson(response);
      documents.add(newDocument);

      AppUtils.hideLoading();
      AppUtils.showSuccess('Document uploaded successfully');

      // Log the upload event
      AppUtils.logEvent('doctor_document_uploaded', {
        'document_type': documentType,
        'file_size': fileSize,
        'file_extension': file.path.split('.').last,
      });
    } catch (e) {
      AppUtils.hideLoading();
      _logger.e('Error uploading document: $e');
      AppUtils.showError('Failed to upload document: ${e.toString()}');
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> deleteDocument(int documentId) async {
    try {
      final confirmed = await AppUtils.showConfirmDialog(
        title: 'Delete Document',
        message:
            'Are you sure you want to delete this document? This action cannot be undone.',
        confirmText: 'Delete',
        cancelText: 'Cancel',
      );

      if (!confirmed) return;

      AppUtils.showLoading(message: 'Deleting document...');

      await _apiService.deleteDoctorDocument(documentId);
      documents.removeWhere((doc) => doc.id == documentId);

      AppUtils.hideLoading();
      AppUtils.showSuccess('Document deleted successfully');
    } catch (e) {
      AppUtils.hideLoading();
      _logger.e('Error deleting document: $e');
      AppUtils.showError('Failed to delete document');
    }
  }

  Future<void> downloadDocument(DoctorDocument document) async {
    try {
      AppUtils.showLoading(message: 'Downloading document...');

      await _apiService.downloadDoctorDocument(document.id);

      // Save file logic (similar to ECG report download)
      // You'll need to implement file saving based on platform

      AppUtils.hideLoading();
      AppUtils.showSuccess('Document downloaded successfully');
    } catch (e) {
      AppUtils.hideLoading();
      _logger.e('Error downloading document: $e');
      AppUtils.showError('Failed to download document');
    }
  }

  void retryUpload() {
    uploadDocument();
  }

  bool get hasApprovedDocuments => documents.any((doc) => doc.isApproved);

  bool get hasPendingDocuments =>
      documents.any((doc) => doc.isPending || doc.isUnderReview);

  bool get hasRejectedDocuments => documents.any((doc) => doc.isRejected);

  String get overallVerificationStatus {
    if (documents.isEmpty) return 'No documents uploaded';
    if (hasRejectedDocuments) return 'Some documents rejected';
    if (hasPendingDocuments) return 'Under review';
    if (hasApprovedDocuments) return 'Approved';
    return 'Unknown';
  }

  Future<String?> _showDocumentTypeDialog() async {
    String? selectedType;

    await Get.dialog(
      AlertDialog(
        title: const Text('Select Document Type'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: allowedDocumentTypes.length,
            itemBuilder: (context, index) {
              final type = allowedDocumentTypes[index];
              return ListTile(
                title: Text(type),
                onTap: () {
                  selectedType = type;
                  Get.back();
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
        ],
      ),
    );

    return selectedType;
  }
}
