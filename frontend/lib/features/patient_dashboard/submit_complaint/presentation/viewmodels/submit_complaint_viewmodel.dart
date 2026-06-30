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
        // Show success confirmation dialog
        await Get.dialog(
          AlertDialog(
            title: const Text(AppStrings.success),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_outline, color: Colors.green, size: 64),
                SizedBox(height: 16),
                Text(
                  'Your complaint has been successfully submitted and sent to the admin for review.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'You will be notified once it has been processed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back(); // Close dialog
                  Get.back(); // Go back to previous screen
                },
                child: const Text(AppStrings.ok),
              ),
            ],
          ),
          barrierDismissible: false,
        );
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
