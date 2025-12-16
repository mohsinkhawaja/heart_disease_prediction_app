import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/doctor_dashboard/patient_list/presentation/viewmodels/doctor_patient_list_viewmodel.dart';
import 'package:get/get.dart';

class DoctorPatientListView extends GetView<DoctorPatientListViewModel> {
  const DoctorPatientListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(
        title: AppStrings.myPatients,
        backgroundColor: AppColors.background,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: RefreshIndicator(
            onRefresh: controller.fetchAssignedPatients,
            child:
                controller.patientsList.isEmpty
                    ? _buildEmptyState()
                    : _buildPatientList(),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientList() {
    return ListView.builder(
      itemCount: controller.patientsList.length,
      itemBuilder: (context, index) {
        final patient = controller.patientsList[index];
        return PatientListCard(
          patient: patient,
          onTap: () => controller.navigateToPatientReports(patient.id),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_alt_outlined, size: 80, color: AppColors.textLight),
          SizedBox(height: 16),
          Text(
            'No patients assigned yet',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Your patients will appear here after consultation.',
            style: TextStyle(fontSize: 14, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}

// You will also need to create this widget
class PatientListCard extends StatelessWidget {
  final User patient;
  final VoidCallback onTap;

  const PatientListCard({
    super.key,
    required this.patient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.patient.withValues(alpha: 0.1),
          child: Text(
            patient.initials,
            style: const TextStyle(color: AppColors.patient),
          ),
        ),
        title: Text(
          patient.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Patient ID: ${patient.id}'),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: AppColors.textLight,
        ),
      ),
    );
  }
}
