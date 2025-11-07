import 'package:get/get.dart';
import '../viewmodel/patient_profile_viewmodel.dart';

class PatientProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PatientProfileViewModel>(
      () => PatientProfileViewModel(),
    );
  }
}
