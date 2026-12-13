import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:rattha/firebase_options.dart';

/// Initializes Firebase for the generated Android options.
///
/// Returns false instead of crashing so the app always starts as a guest when
/// Firebase is missing or misconfigured.
Future<bool> initializeFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return true;
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization failed: $error\n$stackTrace');
    return false;
  }
}
