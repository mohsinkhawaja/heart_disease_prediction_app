import 'package:frontend/core/services/auth_service.dart';
import 'package:get/get.dart';
import '../../../../routes/app_routes.dart';

class SplashViewModel extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  @override
  void onInit() {
    super.onInit();
    _checkAuthenticationStatus();
  }

  // Future<void> _checkAuthenticationStatus() async {
  //   await Future.delayed(const Duration(seconds: 2));

  //   try {
  //     // Use AuthService for authentication status check
  //     if (_authService.isLoggedIn) {
  //       final route = _authService.getHomeRoute();
  //       Get.offAllNamed(route);
  //     } else {
  //       Get.offAllNamed(AppRoutes.userTypeSelection);
  //     }
  //   } catch (e) {
  //     Get.offAllNamed(AppRoutes.userTypeSelection);
  //   }
  // }
  Future<void> _checkAuthenticationStatus() async {
    // Await session initialization to ensure data is loaded
    await _authService.initializeSession();

    // Check if user is already logged in
    if (_authService.isLoggedIn) {
      final route = _authService.getHomeRoute();
      Get.offAllNamed(route);
    } else {
      // Navigate to user type selection if not logged in
      Get.offAllNamed(AppRoutes.userTypeSelection);
    }
  }
}
