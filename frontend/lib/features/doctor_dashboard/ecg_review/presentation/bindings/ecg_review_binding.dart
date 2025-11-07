// frontend/features/ecg_analysis/presentation/bindings/ecg_review_binding.dart

import 'package:get/get.dart';
import '../viewmodels/ecg_review_viewmodel.dart';

class ECGReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ECGReviewViewModel>(() => ECGReviewViewModel());
  }
}
