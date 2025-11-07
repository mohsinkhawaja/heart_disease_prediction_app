import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/session_service.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize secure storage first
    Get.put<FlutterSecureStorage>(
      const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
        iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
      ),
      permanent: true,
    );

    // Initialize other core services
    Get.put<ApiService>(ApiService(), permanent: true);
    Get.put<SessionService>(
      SessionService(Get.find<FlutterSecureStorage>()),
      permanent: true,
    );
    Get.put<AuthService>(AuthService(), permanent: true);
  }
}
