import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/routes/app_routes.dart';

class DoctorPatientListViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxList<User> patientsList = <User>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAssignedPatients();
  }

  Future<void> fetchAssignedPatients() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getAssignedPatients();

      final patients =
          (response as List)
              .map(
                (patientJson) =>
                    User.fromJson(patientJson as Map<String, dynamic>),
              )
              .toList();

      patientsList.value = patients;
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to fetch patients');
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToPatientReports(int patientId) {
    // Navigate to consultation history filtered by patient
    Get.toNamed(
      AppRoutes.consultationHistory,
      arguments: {'patientId': patientId},
    );
  }
}
