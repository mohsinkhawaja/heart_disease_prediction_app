// frontend/features/admin_dashboard/feedback_management/presentation/viewmodel/feedback_management_viewmodel.dart

import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/models/feedback.dart';
import 'package:frontend/core/constants/app_strings.dart';

class FeedbackManagementViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxList<Feedback> feedbackList = <Feedback>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchFeedback();
  }

  Future<void> fetchFeedback() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getAllFeedback();
      final fetchedFeedback =
          (response['feedback'] as List)
              .map((f) => Feedback.fromJson(f as Map<String, dynamic>))
              .toList();
      feedbackList.value = fetchedFeedback;
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> moderateFeedback(int feedbackId, bool isApproved) async {
    try {
      isLoading.value = true;
      final response = await _apiService.moderateFeedback(
        feedbackId,
        moderation: {'is_approved': isApproved},
      );
      if (response['message'] != null) {
        Get.snackbar(AppStrings.success, 'Feedback moderated.');
        fetchFeedback();
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }
}
