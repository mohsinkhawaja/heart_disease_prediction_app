import 'package:get/get.dart';
import '../viewmodels/heart_rate_monitor_viewmodel.dart';
import '../viewmodels/heart_rate_history_viewmodel.dart';

class HeartRateMonitorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HeartRateMonitorViewModel>(() => HeartRateMonitorViewModel());
  }
}

class HeartRateHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HeartRateHistoryViewModel>(() => HeartRateHistoryViewModel());
  }
}