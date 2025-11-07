import 'package:frontend/features/admin_dashboard/user_management/presentation/viewmodels/user_management_viewmodel.dart';
import 'package:get/get.dart';

class UserManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserManagementViewModel>(() => UserManagementViewModel());
  }
}
