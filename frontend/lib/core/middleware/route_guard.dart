import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/routes/app_routes.dart';

class RouteGuard extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.find<AuthService>();

    // If not authenticated, redirect to login
    if (!authService.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.userTypeSelection);
    }

    // For admin routes, check if user is admin
    if (route?.startsWith('/admin') == true && !authService.isAdmin) {
      return const RouteSettings(name: AppRoutes.userTypeSelection);
    }

    // For doctor routes, check if user is doctor
    if (route?.startsWith('/doctor') == true && !authService.isDoctor) {
      return const RouteSettings(name: AppRoutes.userTypeSelection);
    }

    // For patient routes, check if user is patient
    if (route?.startsWith('/patient') == true && !authService.isPatient) {
      return const RouteSettings(name: AppRoutes.userTypeSelection);
    }

    return null;
  }

  @override
  GetPage? onPageCalled(GetPage? page) {
    return page;
  }

  @override
  List<Bindings>? onBindingsStart(List<Bindings>? bindings) {
    return bindings;
  }

  @override
  Widget onPageBuilt(Widget page) {
    return page;
  }

  @override
  void onPageDispose() {}
}
