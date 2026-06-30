import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/constants/app_strings.dart';

class FindDoctorsViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxList<Map<String, dynamic>> doctors = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDoctors();
  }

  Future<void> fetchDoctors() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getAvailableDoctors();
      final list = (response['doctors'] as List? ?? [])
          .cast<Map<String, dynamic>>();
      doctors.value = list;
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to load doctors');
    } finally {
      isLoading.value = false;
    }
  }
}
