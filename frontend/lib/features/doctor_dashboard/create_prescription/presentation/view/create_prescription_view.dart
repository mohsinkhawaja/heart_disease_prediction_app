import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/features/doctor_dashboard/create_prescription/presentation/viewmodels/create_prescription_viewmodel.dart';
import 'package:get/get.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:frontend/features/auth/widgets/auth_button.dart';

class CreatePrescriptionView extends GetView<CreatePrescriptionViewModel> {
  const CreatePrescriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(
        title: AppStrings.createPrescription,
        backgroundColor: AppColors.background,
      ),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Medication Details',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    controller: controller.medicationNameController,
                    label: AppStrings.medications,
                    hint: 'e.g., Aspirin',
                    validator:
                        (value) =>
                            value!.isEmpty
                                ? 'Medication name is required'
                                : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: controller.dosageController,
                          label: AppStrings.dosage,
                          hint: 'e.g., 81 mg',
                          validator:
                              (value) =>
                                  value!.isEmpty ? 'Dosage is required' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: controller.frequencyController,
                          label: AppStrings.frequency,
                          hint: 'e.g., once daily',
                          validator:
                              (value) =>
                                  value!.isEmpty
                                      ? 'Frequency is required'
                                      : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: controller.durationController,
                    label: AppStrings.duration,
                    hint: 'e.g., 30 days',
                    validator:
                        (value) =>
                            value!.isEmpty ? 'Duration is required' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: controller.instructionsController,
                    label: AppStrings.instructions,
                    hint: 'Additional instructions for the patient',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 32),
                  AuthButton.doctor(
                    text: 'Send Prescription',
                    onPressed: controller.submitPrescription,
                    isLoading: controller.isLoading.value,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
