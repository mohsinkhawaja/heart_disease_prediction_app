import 'package:frontend/features/auth/doctor_auth/presentation/viewmodels/doctor_register_viewmodel.dart';
import 'package:get/get.dart';

class DoctorRegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DoctorRegisterViewModel>(
      () => DoctorRegisterViewModel(),
    );
  }
}
