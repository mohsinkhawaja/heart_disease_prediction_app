import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/services/api_service.dart';
import '../../../../../routes/app_routes.dart';

class PendingReviewsViewModel extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final RxList<Map<String, dynamic>> pendingRecords =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadPendingReviews();
  }

  Future<void> loadPendingReviews() async {
    isLoading.value = true;
    error.value = '';
    try {
      final response = await _api.getPendingEcgReviews(limit: 50);
      final records = response['records'] ?? response['items'] ?? [];
      pendingRecords.assignAll(List<Map<String, dynamic>>.from(records));
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void openReview(Map<String, dynamic> record) {
    Get.toNamed(AppRoutes.ecgReview, arguments: {'record_id': record['id']});
  }

  Color priorityColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'urgent':
        return const Color(0xFFDC3545);
      case 'high':
        return const Color(0xFFFFC107);
      case 'low':
        return const Color(0xFF28A745);
      default:
        return const Color(0xFF17A2B8);
    }
  }
}