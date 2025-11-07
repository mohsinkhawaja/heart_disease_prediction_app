import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/models/complaint.dart';
import 'package:frontend/core/constants/app_strings.dart';

class ComplaintManagementViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxList<Complaint> complaints = <Complaint>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchComplaints();
  }

  Future<void> fetchComplaints() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getAllComplaints();
      final fetchedComplaints =
          (response['complaints'] as List)
              .map((c) => Complaint.fromJson(c as Map<String, dynamic>))
              .toList();
      complaints.value = fetchedComplaints;
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateComplaintStatus(int complaintId, String status) async {
    try {
      isLoading.value = true;
      final response = await _apiService.updateComplaint(
        complaintId,
        status: status,
      );
      if (response['id'] != null) {
        Get.snackbar(AppStrings.success, 'Complaint status updated.');
        fetchComplaints();
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resolveComplaint(int complaintId) async {
    // This assumes the admin will provide a response
    await updateComplaintStatus(complaintId, 'resolved');
  }
}
