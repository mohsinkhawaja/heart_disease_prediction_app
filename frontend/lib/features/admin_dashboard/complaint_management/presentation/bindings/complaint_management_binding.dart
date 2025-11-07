import 'package:frontend/features/admin_dashboard/complaint_management/presentation/viewmodels/complaint_management_viewmodel.dart';
import 'package:get/get.dart';

class ComplaintManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ComplaintManagementViewModel>(
      () => ComplaintManagementViewModel(),
    );
  }
}
