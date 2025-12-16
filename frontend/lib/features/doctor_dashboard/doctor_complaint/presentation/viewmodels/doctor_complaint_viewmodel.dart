import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/constants/app_strings.dart';

class DoctorComplaintViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final RxString selectedCategory = 'technical'.obs;
  final RxString selectedPriority = 'normal'.obs;

  final RxBool isLoading = false.obs;

  final List<String> categories = ['technical', 'service', 'billing', 'other'];

  final List<String> priorities = ['low', 'normal', 'high', 'urgent'];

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
    if (value.length < 10) {
      return 'Description must be at least 10 characters';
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
        'priority': selectedPriority.value,
      };

      final response = await _apiService.submitDoctorComplaint(complaintData);

      if (response['id'] != null) {
        Get.snackbar(
          AppStrings.success,
          'Complaint submitted successfully',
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
        'Failed to submit complaint',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
