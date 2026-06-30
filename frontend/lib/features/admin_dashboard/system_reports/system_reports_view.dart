import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/services/api_service.dart';
import '../../../core/shared_widgets/custom_appbar.dart';

class SystemReportsView extends StatelessWidget {
  const SystemReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = <String, dynamic>{}.obs;
    final isLoading = true.obs;
    final error = ''.obs;

    void loadStats() async {
      isLoading.value = true;
      error.value = '';
      try {
        final data = await Get.find<ApiService>().getAdminDashboardStats();
        stats.value = data;
      } catch (e) {
        error.value = e.toString();
      } finally {
        isLoading.value = false;
      }
    }

    loadStats();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar.admin(
        title: 'System Reports',
      ),
      body: Obx(() {
        if (isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (error.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                const SizedBox(height: 12),
                Text(error.value, style: AppFonts.bodyMedium),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: loadStats,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final users = stats['users'] as Map? ?? {};
        final ecg = stats['ecg_records'] as Map? ?? {};
        final complaints = stats['complaints'] as Map? ?? {};
        final feedback = stats['feedback'] as Map? ?? {};

        return RefreshIndicator(
          onRefresh: () async => loadStats(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader('User Statistics'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total Users', '${users['total'] ?? 0}', Icons.people, AppColors.primary, '${users['trend_patients'] ?? ''}', subtitle: 'All roles')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Patients', '${users['patients'] ?? 0}', Icons.person_outline, AppColors.patient, '${users['trend_patients'] ?? ''}')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Doctors', '${users['doctors'] ?? 0}', Icons.medical_services_outlined, AppColors.doctor, '${users['trend_doctors'] ?? ''}')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Pending Approval', '${users['pending_doctors'] ?? 0}', Icons.pending_outlined, AppColors.warning, '', valueColor: AppColors.warning)),
                  ],
                ),
                const SizedBox(height: 24),
                _buildHeader('ECG Analysis'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total ECGs', '${ecg['total'] ?? 0}', Icons.monitor_heart_outlined, AppColors.primary, '${ecg['trend_reports'] ?? ''}')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Pending Review', '${ecg['pending_reviews'] ?? 0}', Icons.hourglass_empty, AppColors.warning, '', valueColor: AppColors.warning)),
                  ],
                ),
                const SizedBox(height: 12),
                _buildStatCard('Urgent Cases', '${ecg['urgent_cases'] ?? 0}', Icons.emergency, AppColors.error, '', valueColor: AppColors.error, fullWidth: true),
                const SizedBox(height: 24),
                _buildHeader('Complaints & Feedback'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Complaints', '${complaints['total'] ?? 0}', Icons.report_outlined, AppColors.accent, '${complaints['trend_complaints'] ?? ''}')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Open', '${complaints['open'] ?? 0}', Icons.report_problem_outlined, AppColors.error, '', valueColor: AppColors.error)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total Feedback', '${feedback['total'] ?? 0}', Icons.star_outline, AppColors.warning, '${feedback['trend_feedback'] ?? ''}')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildStatCard('Pending Moderation', '${feedback['pending_moderation'] ?? 0}', Icons.pending, AppColors.info, '')),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHeader(String title) {
    return Text(
      title,
      style: AppFonts.titleSmall.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    String trend, {
    Color? valueColor,
    String? subtitle,
    bool fullWidth = false,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const Spacer(),
                if (trend.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: (trend.startsWith('+') ? AppColors.success : AppColors.error)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      trend,
                      style: AppFonts.labelSmall.copyWith(
                        color: trend.startsWith('+') ? AppColors.success : AppColors.error,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: AppFonts.headlineMedium.copyWith(
                color: valueColor ?? AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle ?? label,
              style: AppFonts.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}