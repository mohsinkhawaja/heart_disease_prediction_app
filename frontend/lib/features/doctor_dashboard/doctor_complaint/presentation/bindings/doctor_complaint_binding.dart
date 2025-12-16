import 'package:get/get.dart';
import 'package:frontend/features/doctor_dashboard/doctor_complaint/presentation/viewmodels/doctor_complaint_viewmodel.dart';

class DoctorComplaintBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DoctorComplaintViewModel>(() => DoctorComplaintViewModel());
  }
}
