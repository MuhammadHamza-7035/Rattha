import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rattha/app.dart';
import 'package:rattha/core/firebase/firebase_bootstrap.dart';
import 'package:rattha/features/auth/auth_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await initializeFirebase();
  runApp(
    ProviderScope(
      overrides: [firebaseAvailableProvider.overrideWithValue(firebaseReady)],
      child: const RatthaApp(),
    ),
  );
}
