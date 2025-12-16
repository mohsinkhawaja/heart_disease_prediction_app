// frontend/features/ecg_analysis/presentation/viewmodels/ecg_review_viewmodel.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/models/ecg_record.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/routes/app_routes.dart';

class ECGReviewViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final Rx<ECGRecord?> ecgRecord = Rx<ECGRecord?>(null);
  final TextEditingController diagnosisController = TextEditingController();
  final TextEditingController commentsController = TextEditingController();
  final RxString selectedPriority = ''.obs;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    final recordId = Get.arguments as int?;
    if (recordId != null) {
      fetchECGRecord(recordId);
    }
  }

  Future<void> fetchECGRecord(int recordId) async {
    try {
      isLoading.value = true;
      final response = await _apiService.getEcgRecord(recordId);
      ecgRecord.value = ECGRecord.fromJson(response);
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitReview() async {
    if (!formKey.currentState!.validate()) return;
    if (ecgRecord.value == null) return;

    try {
      isLoading.value = true;
      final data = {
        'diagnosis': diagnosisController.text,
        'comments':
            commentsController.text.isNotEmpty ? commentsController.text : null,
        'priority_level':
            selectedPriority.value.isNotEmpty
                ? selectedPriority.value
                : 'normal',
      };

      final response = await _apiService.reviewEcgRecord(
        ecgRecord.value!.id,
        data: data,
      );

      if (response['message'] != null) {
        Get.snackbar(AppStrings.success, response['message']);
        Get.offNamed(AppRoutes.doctorDashboard);
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToPrescription() {
    if (ecgRecord.value != null) {
      Get.toNamed(
        AppRoutes.createPrescription,
        arguments: {
          'ecgRecordId': ecgRecord.value!.id,
          'patientId': ecgRecord.value!.patientId, // Added patientId
        },
      );
    }
  }
}
