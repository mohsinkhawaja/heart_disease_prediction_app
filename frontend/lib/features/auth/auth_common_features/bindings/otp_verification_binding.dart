import 'package:frontend/features/auth/auth_common_features/viewmodel/otp_verification_viewmodel.dart';
import 'package:get/get.dart';

class OtpVerificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OtpVerificationViewModel>(() => OtpVerificationViewModel());
  }
}
