import 'package:frontend/features/auth/auth_common_features/viewmodel/reset_password_viewmodel.dart';
import 'package:get/get.dart';

class ResetPasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ResetPasswordViewModel>(() => ResetPasswordViewModel());
  }
}
