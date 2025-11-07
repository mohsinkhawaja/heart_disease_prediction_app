import 'package:frontend/features/auth/admin_auth/presentation/viewmodels/admin_login_viewmodel.dart';
import 'package:get/get.dart';

class AdminLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminLoginViewModel>(() => AdminLoginViewModel());
  }
}
