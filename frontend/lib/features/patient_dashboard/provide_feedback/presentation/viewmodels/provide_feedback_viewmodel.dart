// frontend/features/patient_dashboard/provide_feedback/presentation/viewmodel/provide_feedback_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/constants/app_strings.dart';

class ProvideFeedbackViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController reviewTextController = TextEditingController();
  final RxDouble rating = 0.0.obs;

  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    reviewTextController.dispose();
    super.onClose();
  }

  String? validateReviewText(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please write your feedback';
    }
    return null;
  }

  void setRating(double newRating) {
    rating.value = newRating;
  }

  Future<void> submitFeedback() async {
    if (!formKey.currentState!.validate()) {
      return;
    }
    if (rating.value == 0) {
      Get.snackbar(AppStrings.error, 'Please provide a rating');
      return;
    }

    try {
      isLoading.value = true;
      final feedbackData = {
        'feedback_type': 'app', // Assuming this is for app feedback
        'rating': rating.value,
        'review_text': reviewTextController.text.trim(),
      };
      final response = await _apiService.submitFeedback(feedbackData);

      if (response['id'] != null) {
        Get.snackbar(AppStrings.success, AppStrings.feedbackSubmitted);
        Get.back();
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to submit feedback');
    } finally {
      isLoading.value = false;
    }
  }
}
