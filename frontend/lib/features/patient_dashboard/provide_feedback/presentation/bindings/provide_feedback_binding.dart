import 'package:frontend/features/patient_dashboard/provide_feedback/presentation/viewmodels/provide_feedback_viewmodel.dart';
import 'package:get/get.dart';

class ProvideFeedbackBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProvideFeedbackViewModel>(() => ProvideFeedbackViewModel());
  }
}
