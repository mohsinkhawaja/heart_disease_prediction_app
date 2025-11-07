import 'package:flutter/material.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  final AuthService _authService = Get.find<AuthService>();

  @override
  RouteSettings? redirect(String? route) {
    // This check is now synchronous
    if (_authService.isLoggedIn) {
      return null; // Allow access to the protected route
    }

    // Redirect to login if not authenticated
    return const RouteSettings(name: AppRoutes.patientLogin);
  }
}
