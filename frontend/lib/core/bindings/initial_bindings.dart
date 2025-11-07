// frontend/lib/core/bindings/initial_bindings.dart

import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/core/services/session_service.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/core/services/google_auth_service.dart';
import 'package:frontend/core/services/audio_service.dart';
import 'package:frontend/core/services/logger_service.dart';
import 'package:frontend/core/repository/ecg_repository.dart';
import 'package:frontend/core/services/websocket_service.dart';

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    // Core services that need to be available throughout the app
    const secureStorage = FlutterSecureStorage();
    // Register logger first so other services can safely resolve it
    Get.put<LoggerService>(LoggerService(), permanent: true);
    Get.put<SessionService>(SessionService(secureStorage), permanent: true);
    Get.put<ApiService>(ApiService(), permanent: true);
    Get.put<AuthService>(AuthService(), permanent: true);
    Get.put<GoogleAuthService>(GoogleAuthService(), permanent: true);
    Get.put<AudioService>(AudioService(), permanent: true);
    Get.put<EcgRepository>(EcgRepository(), permanent: true);
    Get.put<WebSocketService>(WebSocketService(), permanent: true);
  }
}
