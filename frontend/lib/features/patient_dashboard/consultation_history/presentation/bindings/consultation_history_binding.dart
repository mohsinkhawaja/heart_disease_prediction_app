import 'package:frontend/features/patient_dashboard/consultation_history/presentation/viewmodels/consultation_history_viewmodel.dart';
import 'package:get/get.dart';

class ConsultationHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConsultationHistoryViewModel>(
      () => ConsultationHistoryViewModel(),
    );
  }
}
