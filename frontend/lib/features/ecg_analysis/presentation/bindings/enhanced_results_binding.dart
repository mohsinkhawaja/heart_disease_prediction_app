// frontend/lib/features/enhanced_results/presentation/bindings/enhanced_results_binding.dart

import 'package:get/get.dart';
import 'package:frontend/features/ecg_analysis/presentation/viewmodels/enhanced_results_viewmodel.dart';

class EnhancedResultsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EnhancedResultsViewModel>(() => EnhancedResultsViewModel());
  }
}
