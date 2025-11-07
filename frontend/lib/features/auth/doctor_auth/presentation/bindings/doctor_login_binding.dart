import 'package:frontend/features/auth/doctor_auth/presentation/viewmodels/doctor_login_viewmodel.dart';
import 'package:get/get.dart';

class DoctorLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DoctorLoginViewModel>(
      () => DoctorLoginViewModel(),
    );
  }
}
