// frontend/lib/features/multi_modal_analysis/presentation/bindings/multi_modal_upload_binding.dart

import 'package:get/get.dart';
import 'package:frontend/features/ecg_analysis/presentation/viewmodels/multi_modal_viewmodel.dart';

class MultiModalUploadBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MultiModalViewModel>(() => MultiModalViewModel());
  }
}
