import 'package:frontend/features/admin_dashboard/doctor_approval/presentation/viewmodels/doctor_approval_viewmodel.dart';
import 'package:get/get.dart';

class DoctorApprovalBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DoctorApprovalViewModel>(() => DoctorApprovalViewModel());
  }
}
