import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/services/api_service.dart';
import '../../../core/shared_widgets/custom_appbar.dart';

class EcgReportsManagementView extends StatelessWidget {
  const EcgReportsManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final records = <Map<String, dynamic>>[].obs;
    final isLoading = true.obs;
    final error = ''.obs;
    final selectedFilter = 'all'.obs;

    Future<void> loadRecords() async {
      isLoading.value = true;
      error.value = '';
      try {
        final filter = selectedFilter.value == 'all' ? null : selectedFilter.value;
        final data = await Get.find<ApiService>().getEcgRecords(
          limit: 50,
          statusFilter: filter,
        );
        final list = data['records'] ?? data['items'] ?? [];
        records.assignAll(List<Map<String, dynamic>>.from(list));
      } catch (e) {
        error.value = e.toString();
      } finally {
        isLoading.value = false;
      }
    }

    loadRecords();

    const filters = ['all', 'pending', 'reviewed', 'urgent'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar.admin(
        title: 'ECG Reports',
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Obx(() => Row(
              children: filters.map((f) {
                final selected = selectedFilter.value == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      f[0].toUpperCase() + f.substring(1),
                      style: AppFonts.labelSmall.copyWith(
                        color: selected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: selected,
                    onSelected: (_) {
                      selectedFilter.value = f;
                      loadRecords();
                    },
                    selectedColor: AppColors.admin,
                    backgroundColor: AppColors.surfaceVariant,
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            )),
          ),
          Expanded(
            child: Obx(() {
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
                      Text(error.value, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: loadRecords, child: const Text('Retry')),
                    ],
                  ),
                );
              }
              if (records.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monitor_heart_outlined, size: 64, color: AppColors.textLight),
                      const SizedBox(height: 12),
                      Text(
                        'No ECG records found',
                        style: AppFonts.bodyLarge.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: loadRecords,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: records.length,
                  itemBuilder: (context, i) => _buildRecordCard(records[i]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(Map<String, dynamic> record) {
    final reviewed = record['is_reviewed'] == true;
    final priority = record['priority_level'] as String? ?? 'normal';
    final patientName = record['patient_name'] ?? record['patient']?['full_name'] ?? 'Patient #${record['patient_id']}';
    final createdAt = (record['created_at'] as String? ?? '').replaceFirst('T', ' ');
    final shortDate = createdAt.length >= 10 ? createdAt.substring(0, 10) : createdAt;

    Color priorityColor;
    switch (priority) {
      case 'urgent':
        priorityColor = AppColors.error;
        break;
      case 'high':
        priorityColor = AppColors.warning;
        break;
      default:
        priorityColor = AppColors.info;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: priorityColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.monitor_heart, color: priorityColor, size: 22),
        ),
        title: Text(
          patientName,
          style: AppFonts.labelLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Submitted: $shortDate',
              style: AppFonts.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    priority.toUpperCase(),
                    style: AppFonts.labelSmall.copyWith(
                      color: priorityColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (reviewed ? AppColors.success : AppColors.warning).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    reviewed ? 'REVIEWED' : 'PENDING',
                    style: AppFonts.labelSmall.copyWith(
                      color: reviewed ? AppColors.success : AppColors.warning,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}