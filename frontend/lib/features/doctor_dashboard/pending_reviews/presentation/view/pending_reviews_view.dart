import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:get/get.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/features/doctor_dashboard/patient_list/presentation/viewmodels/doctor_patient_list_viewmodel.dart';

class PendingReviewsView extends GetView<DoctorPatientListViewModel> {
  const PendingReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(
        title: 'Pending Reviews',
        backgroundColor: AppColors.background,
      ),
      body: const Center(child: Text('Pending Reviews - Coming Soon')),
    );
  }
}
