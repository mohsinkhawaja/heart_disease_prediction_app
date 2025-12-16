import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/widgets/auth_button.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:frontend/features/doctor_dashboard/doctor_feedback/presentation/viewmodels/doctor_feedback_viewmodel.dart';
import 'package:get/get.dart';

class DoctorFeedbackView extends GetView<DoctorFeedbackViewModel> {
  const DoctorFeedbackView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.doctor(
        title: 'Rate the App',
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
                    'Share Your Experience',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your feedback helps us improve the platform for all healthcare professionals.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Star Rating Section
                  _buildRatingSection(),
                  const SizedBox(height: 24),

                  // Feedback Type
                  _buildFeedbackTypeDropdown(),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: controller.titleController,
                    label: 'Title',
                    hint: 'Brief summary of your feedback',
                    prefixIcon: Icons.title,
                    validator: controller.validateTitle,
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: controller.reviewTextController,
                    label: 'Detailed Feedback',
                    hint: 'Share your thoughts and suggestions...',
                    maxLines: 5,
                    prefixIcon: Icons.rate_review_outlined,
                    validator: controller.validateReviewText,
                  ),
                  const SizedBox(height: 16),

                  // Anonymous Option
                  _buildAnonymousCheckbox(),
                  const SizedBox(height: 32),

                  AuthButton.doctor(
                    text: 'Submit Feedback',
                    onPressed: controller.submitFeedback,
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

  Widget _buildRatingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Overall Rating',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  index < controller.rating.value
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: Colors.amber,
                  size: 40,
                ),
                onPressed: () => controller.setRating(index + 1.0),
              );
            }),
          ),
        ),
        Obx(
          () => Text(
            controller.rating.value > 0
                ? '${controller.rating.value.toInt()} / 5'
                : 'Tap to rate',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Feedback Type',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => DropdownButtonFormField<String>(
            value: controller.selectedFeedbackType.value,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.feedback_outlined),
              border: OutlineInputBorder(),
            ),
            items:
                controller.feedbackTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type.capitalize ?? type),
                  );
                }).toList(),
            onChanged: (value) {
              if (value != null) {
                controller.selectedFeedbackType.value = value;
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAnonymousCheckbox() {
    return Obx(
      () => CheckboxListTile(
        title: const Text('Submit anonymously'),
        subtitle: const Text('Your identity will not be shared'),
        value: controller.isAnonymous.value,
        onChanged: (value) {
          controller.isAnonymous.value = value ?? false;
        },
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
