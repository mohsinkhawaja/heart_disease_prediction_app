import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:frontend/features/doctor_dashboard/doctor_complaint/presentation/viewmodels/doctor_complaint_viewmodel.dart';
import 'package:get/get.dart';
import 'package:frontend/features/auth/widgets/auth_button.dart';

class DoctorComplaintView extends GetView<DoctorComplaintViewModel> {
  const DoctorComplaintView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(
        title: 'Submit Complaint',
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    'Report an Issue',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Help us improve by reporting technical issues, service problems, or other concerns.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  CustomTextField(
                    controller: controller.subjectController,
                    label: 'Subject',
                    hint: 'Brief summary of the issue',
                    prefixIcon: Icons.subject,
                    validator: controller.validateSubject,
                  ),
                  const SizedBox(height: 16),
                  _buildCategoryDropdown(),
                  const SizedBox(height: 16),
                  _buildPriorityDropdown(),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: controller.descriptionController,
                    label: 'Description',
                    hint: 'Provide detailed information about your complaint',
                    prefixIcon: Icons.description,
                    maxLines: 5,
                    validator: controller.validateDescription,
                  ),
                  const SizedBox(height: 32),
                  AuthButton.doctor(
                    text: 'Submit Complaint',
                    onPressed: controller.submitComplaint,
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

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => DropdownButtonFormField<String>(
            value: controller.selectedCategory.value,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.category_outlined),
              border: OutlineInputBorder(),
            ),
            items:
                controller.categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category.capitalize ?? category),
                  );
                }).toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectedCategory.value = value;
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => DropdownButtonFormField<String>(
            value: controller.selectedPriority.value,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.priority_high),
              border: OutlineInputBorder(),
            ),
            items:
                controller.priorities.map((priority) {
                  return DropdownMenuItem<String>(
                    value: priority,
                    child: Text(priority.capitalize ?? priority),
                  );
                }).toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectedPriority.value = value;
              }
            },
          ),
        ),
      ],
    );
  }
}
