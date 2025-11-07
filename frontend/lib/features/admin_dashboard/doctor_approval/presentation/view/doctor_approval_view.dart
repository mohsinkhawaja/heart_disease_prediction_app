import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/admin_dashboard/doctor_approval/presentation/viewmodels/doctor_approval_viewmodel.dart';
import 'package:frontend/features/admin_dashboard/doctor_approval/presentation/widgets/doctor_verification_card.dart';
import 'package:get/get.dart';
import 'dart:convert';

class DoctorApprovalView extends GetView<DoctorApprovalViewModel> {
  const DoctorApprovalView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.admin(
        title: AppStrings.doctorApproval,
        actions: [
          IconButton(
            onPressed: _showAuthTestDialog,
            icon: const Icon(Icons.security),
            tooltip: 'Test Authentication Flows',
          ),
        ],
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.fetchPendingDoctors,
            child: Column(
              children: [
                // Statistics Card
                _buildStatisticsCard(),
                const SizedBox(height: 8),
                // Doctors List
                Expanded(
                  child:
                      controller.pendingDoctors.isEmpty
                          ? _buildEmptyState()
                          : _buildDoctorList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              'Pending Review',
              controller.pendingDoctors.length.toString(),
              Icons.pending_actions,
            ),
          ),
          Container(height: 40, width: 1, color: Colors.white30),
          Expanded(
            child: _buildStatItem(
              'Total Doctors',
              '${controller.pendingDoctors.length}+', // Placeholder
              Icons.medical_services,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDoctorList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: controller.pendingDoctors.length,
      itemBuilder: (context, index) {
        final doctor = controller.pendingDoctors[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DoctorVerificationCard(
            doctor: doctor,
            onApprove: () => _showVerificationDialog(doctor, true),
            onReject: () => _showVerificationDialog(doctor, false),
            onViewDetails: () => _showDoctorDetails(doctor),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.how_to_reg_outlined, size: 80, color: AppColors.textLight),
          SizedBox(height: 16),
          Text(
            'No pending doctor applications',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Check back later for new applications.',
            style: TextStyle(fontSize: 14, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  void _showVerificationDialog(User doctor, bool isApproval) {
    final TextEditingController notesController = TextEditingController();
    final TextEditingController rejectionReasonController =
        TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text(isApproval ? 'Approve Doctor' : 'Reject Doctor'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dr. ${doctor.fullName}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(doctor.email),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Verification Notes',
                hintText: 'Add notes about the verification...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            if (!isApproval) ...[
              const SizedBox(height: 12),
              TextField(
                controller: rejectionReasonController,
                decoration: const InputDecoration(
                  labelText: 'Rejection Reason',
                  hintText: 'Specify reason for rejection...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              if (isApproval) {
                controller.approveDoctor(
                  doctor.id,
                  notes: notesController.text.trim(),
                );
              } else {
                controller.rejectDoctor(
                  doctor.id,
                  notes: notesController.text.trim(),
                  rejectionReason: rejectionReasonController.text.trim(),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isApproval ? AppColors.success : AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text(isApproval ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
  }

  void _showDoctorDetails(User doctor) {
    Get.dialog(
      Dialog(
        child: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxHeight: 600),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Doctor Details',
                style: Theme.of(Get.context!).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('Full Name', doctor.fullName),
                      _buildDetailRow('Email', doctor.email),
                      _buildDetailRow('Phone', doctor.phone ?? 'Not provided'),
                      _buildDetailRow(
                        'Specialization',
                        doctor.specialization ?? 'Not specified',
                      ),
                      _buildDetailRow(
                        'License Number',
                        doctor.licenseNumber ?? 'Not provided',
                      ),
                      _buildDetailRow(
                        'Years Experience',
                        doctor.yearsExperience?.toString() ?? 'Not specified',
                      ),
                      _buildDetailRow(
                        'Education',
                        doctor.education ?? 'Not provided',
                      ),
                      _buildDetailRow(
                        'Registration Date',
                        doctor.createdAt.toString().substring(0, 19),
                      ),
                      // Doctor Documents Section
                      if (controller.doctorDocuments[doctor.id] != null) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Uploaded Documents:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...controller.doctorDocuments[doctor.id]!.map(
                          (doc) => _buildDocumentRow(doc),
                        ),
                      ] else ...[
                        const SizedBox(height: 16),
                        const Text(
                          'No documents uploaded yet.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textLight,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentRow(dynamic doc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            _getDocumentIcon(doc['document_type']),
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc['document_type'] ?? 'Unknown Document',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Status: ${doc['verification_status'] ?? 'Pending'}',
                  style: TextStyle(
                    fontSize: 11,
                    color: _getStatusColor(doc['verification_status']),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getDocumentIcon(String? docType) {
    switch (docType?.toLowerCase()) {
      case 'medical license':
        return Icons.verified_user;
      case 'medical degree':
        return Icons.school;
      case 'specialty certificate':
        return Icons.workspace_premium;
      default:
        return Icons.description;
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      case 'under_review':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  void _showAuthTestDialog() {
    Get.dialog(
      Dialog(
        child: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxHeight: 600),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.security,
                    color: AppColors.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Authentication Flow Test',
                      style: Theme.of(
                        Get.context!,
                      ).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'This will test all authentication flows including:',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• 👤 Patient registration and login',
                    style: TextStyle(fontSize: 13),
                  ),
                  Text(
                    '• 👩‍⚕️ Doctor registration and login',
                    style: TextStyle(fontSize: 13),
                  ),
                  Text(
                    '• 📱 OTP verification flow',
                    style: TextStyle(fontSize: 13),
                  ),
                  Text(
                    '• 🔐 Password recovery flow',
                    style: TextStyle(fontSize: 13),
                  ),
                  Text(
                    '• 👨‍💼 Admin login verification',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.info, color: Colors.orange.shade700, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        'Test Requirements',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '⚠️ This test will create temporary test accounts and send test emails/OTPs. '
                        'Make sure your email service is configured properly.\n\n'
                        '📧 Email service should be running\n'
                        '🗄️ Database should be accessible\n'
                        '⏱️ Test may take 30-60 seconds to complete',
                        style: TextStyle(fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _runAuthenticationTest,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Run Test'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _runAuthenticationTest() async {
    Get.back(); // Close the dialog first

    // Show loading dialog
    Get.dialog(
      const Dialog(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Running authentication flow tests...'),
              SizedBox(height: 8),
              Text(
                'This may take up to 60 seconds',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final ApiService apiService = Get.find<ApiService>();
      final results = await apiService.testCompleteAuthFlow();

      Get.back(); // Close loading dialog

      // Show results dialog
      _showTestResults(results);
    } catch (e) {
      Get.back(); // Close loading dialog

      Get.snackbar(
        'Test Error',
        'Failed to run authentication test: ${e.toString()}',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    }
  }

  void _showTestResults(Map<String, dynamic> results) {
    final overallSuccess = results['overall_success'] == true;

    Get.dialog(
      Dialog(
        child: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxHeight: 700),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: overallSuccess ? AppColors.success : AppColors.error,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      overallSuccess ? Icons.check_circle : Icons.error,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        overallSuccess
                            ? '✅ Tests Completed Successfully'
                            : '❌ Some Tests Failed',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Test results
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTestResultItem(
                        '👤 Patient Flow',
                        results['patient_test'],
                      ),
                      _buildTestResultItem(
                        '👩‍⚕️ Doctor Flow',
                        results['doctor_test'],
                      ),
                      _buildTestResultItem(
                        '📱 OTP Verification',
                        results['otp_test'],
                      ),
                      _buildTestResultItem(
                        '🔐 Password Recovery',
                        results['password_recovery_test'],
                      ),
                      _buildTestResultItem(
                        '👨‍💼 Admin Login',
                        results['admin_test'],
                      ),

                      const SizedBox(height: 16),

                      // Raw results
                      ExpansionTile(
                        title: const Text('📊 Detailed Results (JSON)'),
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SelectableText(
                              const JsonEncoder.withIndent(
                                '  ',
                              ).convert(results),
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Close'),
                  ),
                  if (!overallSuccess) ...[
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _runAuthenticationTest,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Re-run Test'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warning,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTestResultItem(String title, dynamic result) {
    if (result == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.help_outline, color: AppColors.textLight),
          title: Text(title),
          subtitle: const Text('Test not run'),
        ),
      );
    }

    final bool success = result['success'] == true;
    final String error = result['error']?.toString() ?? '';

    return Card(
      child: ExpansionTile(
        leading: Icon(
          success ? Icons.check_circle : Icons.error,
          color: success ? AppColors.success : AppColors.error,
        ),
        title: Text(title),
        subtitle: Text(
          success
              ? '✅ Passed'
              : '❌ Failed: ${error.length > 40 ? '${error.substring(0, 40)}...' : error}',
          style: TextStyle(
            color: success ? AppColors.success : AppColors.error,
            fontSize: 12,
          ),
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(6),
            ),
            child: SelectableText(
              const JsonEncoder.withIndent('  ').convert(result),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
