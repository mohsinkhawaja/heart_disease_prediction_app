import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/routes/app_routes.dart';

class CreatePrescriptionViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController medicationNameController =
      TextEditingController();
  final TextEditingController dosageController = TextEditingController();
  final TextEditingController frequencyController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  final TextEditingController instructionsController = TextEditingController();

  late final int ecgRecordId;
  late final int patientId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null &&
        args['ecgRecordId'] != null &&
        args['patientId'] != null) {
      ecgRecordId = args['ecgRecordId'];
      patientId = args['patientId'];
    } else {
      Get.snackbar(AppStrings.error, 'Missing record or patient ID.');
      Get.back();
    }
  }

  Future<void> submitPrescription() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      final prescriptionData = {
        'patient_id': patientId,
        'ecg_record_id': ecgRecordId,
        'diagnosis':
            'Placeholder Diagnosis', // You'll get this from the review view
        'medications': [
          {
            'name': medicationNameController.text,
            'dosage': dosageController.text,
            'frequency': frequencyController.text,
            'duration': durationController.text,
            'instructions': instructionsController.text,
          },
        ],
      };

      final response = await _apiService.createPrescription(prescriptionData);

      if (response['id'] != null) {
        Get.snackbar(
          AppStrings.success,
          'Prescription created and sent to patient!',
        );
        Get.offAllNamed(AppRoutes.doctorDashboard);
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }
}
