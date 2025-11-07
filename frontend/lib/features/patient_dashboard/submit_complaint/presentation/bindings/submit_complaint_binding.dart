import 'package:frontend/features/patient_dashboard/submit_complaint/presentation/viewmodels/submit_complaint_viewmodel.dart';
import 'package:get/get.dart';

class SubmitComplaintBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SubmitComplaintViewModel>(() => SubmitComplaintViewModel());
  }
}
