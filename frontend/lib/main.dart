import 'package:flutter/material.dart';
import 'package:frontend/core/services/network_service.dart';
import 'package:frontend/core/config/app_dependencies.dart';
import 'package:frontend/core/bindings/initial_bindings.dart';
import 'package:get/get.dart';
// Firebase
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';
// import 'package:firebase_analytics/firebase_analytics.dart';
// import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

// bool _firebaseReady = false;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  // try {
  //   await Firebase.initializeApp(
  //     options: DefaultFirebaseOptions.currentPlatform,
  //   );
  //   _firebaseReady = true;
  //   // Set up Crashlytics error handling (non-blocking)
  //   FlutterError.onError = (FlutterErrorDetails details) {
  //     FirebaseCrashlytics.instance.recordFlutterError(details);
  //   };
  // } catch (e) {
  //   // Firebase not configured yet (placeholder options) - continue without it
  //   _firebaseReady = false;
  // }

  // Optionally set analytics observer later via navigatorObservers

  // Initialize core services first
  await initServices();

  // Initialize app dependencies
  await AppDependencies.init();
  // Disable Impeller if enabled by default

  // const bool useImpeller = false;
  runApp(const MyApp());
}

Future<void> initServices() async {
  // Register network service
  Get.put<NetworkService>(NetworkService(), permanent: true);

  // Initialize core bindings - this will handle all service initialization
  InitialBindings().dependencies();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // final analytics = _firebaseReady ? FirebaseAnalytics.instance : null;
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,
      defaultTransition: Transition.fade,
      transitionDuration: const Duration(milliseconds: 200),
      smartManagement: SmartManagement.full,
      // navigatorObservers: [
      //   if (analytics != null) FirebaseAnalyticsObserver(analytics: analytics),
      // ],
    );
  }
}
