import 'package:frontend/features/auth/patient_auth/presentation/viewmodels/patient_register_viewmodel.dart';
import 'package:get/get.dart';

class PatientRegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PatientRegisterViewModel>(
      () => PatientRegisterViewModel(),
    );
  }
}
