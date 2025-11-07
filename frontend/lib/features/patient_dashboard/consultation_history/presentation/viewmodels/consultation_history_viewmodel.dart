import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/models/ecg_record.dart';
import 'package:frontend/core/constants/app_strings.dart';

class ConsultationHistoryViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxList<ECGRecord> historyList = <ECGRecord>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchConsultationHistory();
  }

  Future<void> fetchConsultationHistory() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getEcgRecords();

      final records =
          (response['records'] as List)
              .map(
                (recordJson) =>
                    ECGRecord.fromJson(recordJson as Map<String, dynamic>),
              )
              .toList();

      historyList.value = records;
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to fetch consultation history');
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToReportDetails(int recordId) {
    // Pass enhanced data format for EnhancedResultsView
    Get.toNamed(
      AppRoutes.ecgResults,
      arguments: {'analysisType': 'ecg_image', 'recordId': recordId},
    );
  }
}
