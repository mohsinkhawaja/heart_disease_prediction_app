import 'package:get/get.dart';
import '../viewmodels/multi_modal_viewmodel.dart';

class MultiModalBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MultiModalViewModel>(() => MultiModalViewModel());
  }
}
