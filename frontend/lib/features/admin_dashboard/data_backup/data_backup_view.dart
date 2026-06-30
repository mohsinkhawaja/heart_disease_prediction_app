import 'dart:io' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
// ignore: avoid_web_libraries_in_flutter
import 'package:universal_html/html.dart' as html;
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/services/api_service.dart';
import '../../../core/shared_widgets/custom_appbar.dart';

class DataBackupView extends StatelessWidget {
  const DataBackupView({super.key});

  Future<void> _downloadExport(
    RxBool isExporting,
    Future<dynamic> Function() request,
    String filenamePrefix,
  ) async {
    if (isExporting.value) return;
    isExporting.value = true;
    try {
      final response = await request();
      final bytes = response.bodyBytes;
      final extension = filenamePrefix.contains('backup') ||
              filenamePrefix.contains('feedback')
          ? 'zip'
          : 'csv';
      final filename =
          '${filenamePrefix}_${DateTime.now().millisecondsSinceEpoch}.$extension';

      if (kIsWeb) {
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        html.AnchorElement(href: url)
          ..setAttribute('download', filename)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/$filename';
        final file = io.File(filePath);
        await file.writeAsBytes(bytes, flush: true);
      }

      Get.snackbar(
        'Success',
        kIsWeb ? 'Export downloaded' : 'Export saved to documents folder',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Export failed: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isExporting.value = false;
    }
  }

  Future<void> _updateSchedule(String key, bool value) async {
    try {
      await Get.find<ApiService>().updateBackupSchedule({key: value});
      Get.snackbar(
        'Saved',
        'Schedule preference saved. Automatic execution is not yet available — run exports manually for now.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save schedule preference',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiService = Get.find<ApiService>();
    final isExportingUsers = false.obs;
    final isExportingEcg = false.obs;
    final isExportingComplaints = false.obs;
    final isExportingFull = false.obs;
    final dailyBackup = true.obs;
    final weeklyBackup = true.obs;
    final monthlyArchive = false.obs;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar.admin(
        title: 'Data Backup',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoBanner(),
            const SizedBox(height: 24),
            Text(
              'Export Options',
              style: AppFonts.titleSmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => Column(
                children: [
                  _buildExportCard(
                    icon: Icons.people_outline,
                    title: 'User Data Export',
                    subtitle: 'Export all patient and doctor records as CSV',
                    color: AppColors.primary,
                    isLoading: isExportingUsers.value,
                    onTap: () => _downloadExport(
                      isExportingUsers,
                      apiService.exportUsers,
                      'users_export',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildExportCard(
                    icon: Icons.monitor_heart_outlined,
                    title: 'ECG Records Export',
                    subtitle: 'Export all ECG analysis results as CSV',
                    color: AppColors.doctor,
                    isLoading: isExportingEcg.value,
                    onTap: () => _downloadExport(
                      isExportingEcg,
                      apiService.exportEcgRecords,
                      'ecg_records_export',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildExportCard(
                    icon: Icons.report_outlined,
                    title: 'Complaints & Feedback',
                    subtitle: 'Export complaint and feedback data',
                    color: AppColors.accent,
                    isLoading: isExportingComplaints.value,
                    onTap: () => _downloadExport(
                      isExportingComplaints,
                      apiService.exportComplaintsFeedback,
                      'complaints_feedback_export',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildExportCard(
                    icon: Icons.storage_outlined,
                    title: 'Full Database Backup',
                    subtitle: 'Create a complete database snapshot (admin only)',
                    color: AppColors.warning,
                    isLoading: isExportingFull.value,
                    onTap: () => _downloadExport(
                      isExportingFull,
                      apiService.exportFullBackup,
                      'full_backup',
                    ),
                    isDestructive: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildScheduleSection(
              dailyBackup,
              weeklyBackup,
              monthlyArchive,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.info, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Exports are generated on demand and logged for audit purposes. '
              'Automatic scheduled backups are not yet available — the toggles below save your preference only.',
              style: AppFonts.bodySmall.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isLoading,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppFonts.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      Icons.download_outlined,
                      color: isDestructive ? AppColors.warning : AppColors.textLight,
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleSection(
    RxBool dailyBackup,
    RxBool weeklyBackup,
    RxBool monthlyArchive,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Automatic Backups',
          style: AppFonts.titleSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildScheduleRow(
                  'Daily Backup',
                  'Every day at 2:00 AM UTC',
                  'daily_backup',
                  dailyBackup,
                ),
                const Divider(height: 24),
                _buildScheduleRow(
                  'Weekly Full Backup',
                  'Every Sunday at 3:00 AM UTC',
                  'weekly_backup',
                  weeklyBackup,
                ),
                const Divider(height: 24),
                _buildScheduleRow(
                  'Monthly Archive',
                  'First day of each month',
                  'monthly_archive',
                  monthlyArchive,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleRow(
    String title,
    String schedule,
    String key,
    RxBool value,
  ) {
    return Obx(
      () => Row(
        children: [
          Icon(
            value.value ? Icons.check_circle : Icons.cancel_outlined,
            color: value.value ? AppColors.success : AppColors.textLight,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.labelMedium.copyWith(color: AppColors.textPrimary),
                ),
                Text(
                  schedule,
                  style: AppFonts.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Switch(
            value: value.value,
            onChanged: (v) {
              value.value = v;
              _updateSchedule(key, v);
            },
            activeColor: AppColors.admin,
          ),
        ],
      ),
    );
  }
}
