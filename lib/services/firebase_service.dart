import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// False until you have run `flutterfire configure`.
bool get isFirebaseReady => Firebase.apps.isNotEmpty;

/// Starts Firebase, and App Check, which stops other apps from using your
/// Firebase project. Does nothing until you have connected Firebase.
Future<void> startFirebase(FirebaseOptions? options) async {
  if (options == null) return;
  await Firebase.initializeApp(options: options);
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleAppAttestProvider(),
  );
}

/// True if [error] happened because Firebase is not connected yet.
bool isFirebaseMissing(Object error) =>
    error is FirebaseException && error.code == 'no-app';

const firebaseMissingMessage =
    'Firebase is not connected yet. Run "flutterfire configure" first.';
