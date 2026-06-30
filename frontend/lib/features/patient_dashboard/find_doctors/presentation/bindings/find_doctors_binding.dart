import 'package:frontend/features/patient_dashboard/find_doctors/presentation/viewmodels/find_doctors_viewmodel.dart';
import 'package:get/get.dart';

class FindDoctorsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FindDoctorsViewModel>(() => FindDoctorsViewModel());
  }
}
