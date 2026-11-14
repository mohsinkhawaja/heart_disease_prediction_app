import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:frontend/core/config/app_dependencies.dart';
import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/core/bindings/initial_bindings.dart';

void main() {
  setUp(() async {
    Get.testMode = true;
    FlutterSecureStorage.setMockInitialValues({});
    InitialBindings().dependencies();
    await AppDependencies.init();
  });

  tearDown(() async => Get.reset());

  testWidgets('App initialization verification', (WidgetTester tester) async {
    // Attempt to pump the app
    await tester.pumpWidget(const MyApp(locale: Locale('en', 'US')));
    await tester.pumpAndSettle(
      const Duration(seconds: 1),
    ); // Wait for animations

    expect(find.byType(MyApp), findsOneWidget);
  });
}
