import 'package:frontend/features/ecg_analysis/presentation/viewmodels/ecg_analysis_viewmodel.dart';
import 'package:get/get.dart';

class ECGAnalysisBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ECGAnalysisViewModel>(
      () => ECGAnalysisViewModel(),
    );
  }
}
