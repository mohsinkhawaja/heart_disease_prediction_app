import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/constants/app_strings.dart';

class DoctorFeedbackViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController reviewTextController = TextEditingController();
  final RxDouble rating = 0.0.obs;
  final RxString selectedFeedbackType = 'app'.obs;
  final RxBool isAnonymous = false.obs;

  final RxBool isLoading = false.obs;

  final List<String> feedbackTypes = ['app', 'service'];

  @override
  void onClose() {
    titleController.dispose();
    reviewTextController.dispose();
    super.onClose();
  }

  String? validateTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please provide a title';
    }
    return null;
  }

  String? validateReviewText(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please write your feedback';
    }
    if (value.length < 10) {
      return 'Feedback must be at least 10 characters';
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
      Get.snackbar(
        AppStrings.error,
        'Please provide a rating',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;
      final feedbackData = {
        'feedback_type': selectedFeedbackType.value,
        'rating': rating.value,
        'title': titleController.text.trim(),
        'review_text': reviewTextController.text.trim(),
        'is_anonymous': isAnonymous.value,
      };

      final response = await _apiService.submitDoctorFeedback(feedbackData);

      if (response['id'] != null) {
        Get.snackbar(
          AppStrings.success,
          'Feedback submitted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.back();
      }
    } on ApiException catch (e) {
      Get.snackbar(
        AppStrings.error,
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        AppStrings.error,
        'Failed to submit feedback',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
