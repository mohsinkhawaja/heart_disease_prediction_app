import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/models/complaint.dart';
import 'package:frontend/core/constants/app_strings.dart';

class SubmitComplaintViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final RxString selectedCategory = Complaint.categories.first.obs;

  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    subjectController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  String? validateSubject(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    return null;
  }

  String? validateDescription(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    return null;
  }

  Future<void> submitComplaint() async {
    if (!formKey.currentState!.validate()) {
      return;
    }
    try {
      isLoading.value = true;
      final complaintData = {
        'subject': subjectController.text.trim(),
        'description': descriptionController.text.trim(),
        'category': selectedCategory.value,
        'priority': 'normal', // Default priority for user complaints
      };
      final response = await _apiService.submitComplaint(complaintData);

      if (response['id'] != null) {
        Get.snackbar(AppStrings.success, AppStrings.complaintSubmitted);
        Get.back();
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to submit complaint');
    } finally {
      isLoading.value = false;
    }
  }
}
