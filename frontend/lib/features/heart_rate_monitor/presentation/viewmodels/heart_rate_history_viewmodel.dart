import 'package:get/get.dart';
import '../../../../core/services/api_service.dart';
import '../../data/heart_rate_result.dart';

class HeartRateHistoryViewModel extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final RxList<HeartRateResult> records = <HeartRateResult>[].obs;
  final RxBool isLoading = false.obs;
  final Rx<Map<String, dynamic>?> stats = Rx<Map<String, dynamic>?>(null);

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      final history = await _api.getHeartRateHistory();
      final statsData = await _api.getHeartRateStats();
      records.assignAll(
        (history as List).map((e) => HeartRateResult.fromJson(e)).toList(),
      );
      stats.value = statsData;
    } catch (e) {
      Get.snackbar('Error', 'Could not load history: $e',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}