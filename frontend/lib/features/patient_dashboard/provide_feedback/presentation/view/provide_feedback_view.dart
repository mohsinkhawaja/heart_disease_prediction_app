import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/auth/widgets/auth_button.dart';
import 'package:frontend/features/auth/widgets/custom_text_field.dart';
import 'package:frontend/features/patient_dashboard/provide_feedback/presentation/viewmodels/provide_feedback_viewmodel.dart';
import 'package:get/get.dart';

class ProvideFeedbackView extends GetView<ProvideFeedbackViewModel> {
  const ProvideFeedbackView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.patient(
        title: AppStrings.provideFeedback,
        backgroundColor: AppColors.patient,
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
                    'Rate Your Experience',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your feedback is valuable and helps us improve our services.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Star Rating Section
                  _buildRatingSection(),
                  const SizedBox(height: 32),

                  CustomTextField(
                    controller: controller.reviewTextController,
                    label: AppStrings.reviewText,
                    hint: 'Write your detailed feedback here...',
                    maxLines: 5,
                    prefixIcon: Icons.rate_review_outlined,
                    validator: controller.validateReviewText,
                  ),
                  const SizedBox(height: 32),

                  AuthButton.patient(
                    text: AppStrings.submitFeedback,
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
      ],
    );
  }
}
