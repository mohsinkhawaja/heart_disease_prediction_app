# Flutter client

See the [root README](../README.md) for the backend and address table. Run Flutter commands in this `frontend/` folder.

```sh
flutter pub get
flutter devices
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

For Android emulation use `http://10.0.2.2:8000` instead. A physical phone needs the development computer's reachable address. The client is not a standalone diagnosis service; data/authentication workflows require the API. Do not rely on a historical hosted default URL.

`lib/core/` contains API services, constants, models and configuration; `lib/features/` contains feature screens/view models; `lib/routes/` defines routing. Assets are declared in `pubspec.yaml`.

```sh
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
flutter build apk --debug --dart-define=API_BASE_URL=YOUR_DEVELOPMENT_API
```

Use Flutter 3.44.0 for the reviewed revision. Android/iOS camera, location, notification, file and storage behavior needs device/platform testing. A debug APK is not a signed production release. No clinical accuracy or medical-device approval is established by building this client.
