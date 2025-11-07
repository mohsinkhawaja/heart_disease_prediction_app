import 'package:get/get.dart';
import '../viewmodel/patient_home_viewmodel.dart';

class PatientHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PatientHomeViewModel>(
      () => PatientHomeViewModel(),
    );
  }
}
