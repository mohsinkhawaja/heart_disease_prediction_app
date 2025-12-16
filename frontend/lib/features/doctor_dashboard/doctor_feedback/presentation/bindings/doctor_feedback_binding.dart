import 'package:get/get.dart';
import 'package:frontend/features/doctor_dashboard/doctor_feedback/presentation/viewmodels/doctor_feedback_viewmodel.dart';

class DoctorFeedbackBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DoctorFeedbackViewModel>(() => DoctorFeedbackViewModel());
  }
}
