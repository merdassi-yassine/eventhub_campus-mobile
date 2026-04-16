import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool get isConfigured =>
      DefaultFirebaseOptions.currentPlatformOrNull != null;

  static Future<void> initializeIfConfigured() async {
    if (Firebase.apps.isNotEmpty) {
      return;
    }

    final options = DefaultFirebaseOptions.currentPlatformOrNull;
    if (options == null) {
      return;
    }

    try {
      await Firebase.initializeApp(options: options);
    } on FirebaseException catch (error) {
      if (error.code != 'duplicate-app') {
        rethrow;
      }
    }
  }
}
