import 'package:frontend/core/services/google_auth_service.dart';
import 'package:get/get.dart';

class AppDependencies {
  static Future<void> init() async {
    // Initialize Firebase (will be done in main.dart)

    // Register services
    Get.put<GoogleAuthService>(GoogleAuthService(), permanent: true);
    // PhoneValidationService is a static utility class, no need to register
  }
}
