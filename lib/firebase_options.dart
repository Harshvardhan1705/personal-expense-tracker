// Placeholder file generated intentionally WITHOUT fake Firebase credentials.
//
// Replace this file by running the FlutterFire CLI against your real Firebase
// project:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure --project=<YOUR_FIREBASE_PROJECT_ID>
//
// That command will also download android/app/google-services.json and wire
// up the Google Services Gradle plugin automatically.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;

/// Default [FirebaseOptions] placeholder until `flutterfire configure` is run.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase is not configured yet for ${defaultTargetPlatform.name}. '
      'Run `flutterfire configure` with your Firebase project and place '
      '`google-services.json` in `android/app/` before running the app.',
    );
  }
}
