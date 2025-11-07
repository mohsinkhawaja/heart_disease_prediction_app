// frontend/features/doctor_dashboard/doctor_profile/presentation/bindings/doctor_profile_binding.dart

import 'package:get/get.dart';
import '../viewmodel/doctor_profile_viewmodel.dart';

class DoctorProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DoctorProfileViewModel>(() => DoctorProfileViewModel());
  }
}
