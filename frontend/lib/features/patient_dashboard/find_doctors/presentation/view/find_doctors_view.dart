import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/patient_dashboard/find_doctors/presentation/viewmodels/find_doctors_viewmodel.dart';
import 'package:get/get.dart';

class FindDoctorsView extends GetView<FindDoctorsViewModel> {
  const FindDoctorsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.patient(
        title: 'Find Doctors',
        backgroundColor: AppColors.patient,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.fetchDoctors,
            child: controller.doctors.isEmpty
                ? _buildEmptyState()
                : _buildDoctorList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorList() {
    return ListView.builder(
      itemCount: controller.doctors.length,
      itemBuilder: (context, index) {
        final doctor = controller.doctors[index];
        final name = doctor['name'] as String? ?? 'Unknown';
        final specialization = doctor['specialization'] as String?;
        final rating = (doctor['rating'] as num?)?.toDouble() ?? 0.0;
        final totalReviews = doctor['total_reviews'] as int? ?? 0;
        final yearsExperience = doctor['years_experience'] as int?;
        final initials = name.isNotEmpty
            ? name.trim().split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join()
            : '?';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.patient.withValues(alpha: 0.1),
              child: Text(
                initials.toUpperCase(),
                style: const TextStyle(color: AppColors.patient),
              ),
            ),
            title: Text(
              'Dr. $name',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (specialization != null && specialization.isNotEmpty)
                  Text(specialization),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text('${rating.toStringAsFixed(1)} ($totalReviews reviews)'),
                    if (yearsExperience != null) ...[
                      const SizedBox(width: 12),
                      Text('$yearsExperience yrs exp'),
                    ],
                  ],
                ),
              ],
            ),
            isThreeLine: true,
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
          Icon(Icons.medical_services_outlined, size: 80, color: AppColors.textLight),
          SizedBox(height: 16),
          Text(
            'No doctors available yet',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Approved doctors will appear here once they join.',
            style: TextStyle(fontSize: 14, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}
