import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:frontend/core/services/network_service.dart';
import 'package:frontend/core/config/app_dependencies.dart';
import 'package:frontend/core/bindings/initial_bindings.dart';
import 'package:frontend/core/translations/app_translations.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  await initServices();
  await AppDependencies.init();

  // Restore saved language preference
  final prefs = await SharedPreferences.getInstance();
  final langCode = prefs.getString('lang_code') ?? 'en';
  final countryCode = prefs.getString('lang_country') ?? 'US';

  runApp(MyApp(locale: Locale(langCode, countryCode)));
}

Future<void> initServices() async {
  // Register network service
  Get.put<NetworkService>(NetworkService(), permanent: true);

  // Initialize core bindings - this will handle all service initialization
  InitialBindings().dependencies();
}

class MyApp extends StatelessWidget {
  final Locale locale;
  const MyApp({super.key, required this.locale});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: locale,
      fallbackLocale: const Locale('en', 'US'),
      translations: AppTranslations(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ur', 'PK'),
        Locale('ar', 'SA'),
        Locale('hi', 'IN'),
      ],
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,
      defaultTransition: Transition.fade,
      transitionDuration: const Duration(milliseconds: 200),
      smartManagement: SmartManagement.full,
    );
  }
}
