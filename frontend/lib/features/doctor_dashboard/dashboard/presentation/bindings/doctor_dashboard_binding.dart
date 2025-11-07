import 'package:frontend/features/doctor_dashboard/dashboard/presentation/viewmodels/doctor_dashboard_viewmodel.dart';
import 'package:get/get.dart';

class DoctorDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DoctorDashboardViewModel>(() => DoctorDashboardViewModel());
  }
}
