import 'package:get/get.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/models/doctor_document.dart';
import 'package:frontend/core/constants/app_strings.dart';

class DoctorApprovalViewModel extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxList<User> pendingDoctors = <User>[].obs;
  final RxMap<int, List<DoctorDocument>> doctorDocuments =
      <int, List<DoctorDocument>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPendingDoctors();
  }

  /// Fetches the list of doctors pending approval from the backend.
  Future<void> fetchPendingDoctors() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getPendingDoctors();

      final doctors =
          (response as List)
              .map(
                (doctorJson) =>
                    User.fromJson(doctorJson as Map<String, dynamic>),
              )
              .toList();

      pendingDoctors.value = doctors;

      // Fetch documents for each doctor
      for (final doctor in doctors) {
        await fetchDoctorDocuments(doctor.id);
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to fetch pending doctors');
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetches documents for a specific doctor
  Future<void> fetchDoctorDocuments(int doctorId) async {
    try {
      final response = await _apiService.getDoctorVerificationDetails(doctorId);
      if (response['documents'] != null) {
        final docs =
            (response['documents'] as List)
                .map((doc) => DoctorDocument.fromJson(doc))
                .toList();
        doctorDocuments[doctorId] = docs;
      }
    } catch (e) {
      // Silently handle document fetch errors
      doctorDocuments[doctorId] = [];
    }
  }

  /// Approves a doctor's registration.
  Future<void> approveDoctor(int doctorId, {String? notes}) async {
    try {
      isLoading.value = true;
      final response = await _apiService.approveDoctor(doctorId);

      if (response['message'] != null) {
        Get.snackbar(AppStrings.success, response['message']);
        pendingDoctors.removeWhere((doctor) => doctor.id == doctorId);
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to approve doctor');
    } finally {
      isLoading.value = false;
    }
  }

  /// Rejects a doctor's registration.
  Future<void> rejectDoctor(
    int doctorId, {
    String? notes,
    String? rejectionReason,
  }) async {
    try {
      isLoading.value = true;
      final response = await _apiService.rejectDoctor(doctorId);

      if (response['message'] != null) {
        Get.snackbar(AppStrings.success, response['message']);
        pendingDoctors.removeWhere((doctor) => doctor.id == doctorId);
      }
    } on ApiException catch (e) {
      Get.snackbar(AppStrings.error, e.message);
    } catch (e) {
      Get.snackbar(AppStrings.error, 'Failed to reject doctor');
    } finally {
      isLoading.value = false;
    }
  }
}
