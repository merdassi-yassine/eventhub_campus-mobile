import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions? get currentPlatformOrNull {
    try {
      return currentPlatform;
    } on UnsupportedError {
      return null;
    }
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform. '
          'Run flutterfire configure or provide platform-specific dart-define values.',
        );
    }
  }

  static FirebaseOptions get android {
    const apiKey = String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
    const messagingSenderId =
        String.fromEnvironment('FIREBASE_ANDROID_MESSAGING_SENDER_ID');
    const projectId = String.fromEnvironment('FIREBASE_ANDROID_PROJECT_ID');
    const storageBucket =
        String.fromEnvironment('FIREBASE_ANDROID_STORAGE_BUCKET');

    if (apiKey.isEmpty ||
        appId.isEmpty ||
        messagingSenderId.isEmpty ||
        projectId.isEmpty) {
      throw UnsupportedError(
        'Android Firebase options are not configured. '
        'Provide FIREBASE_ANDROID_* dart-define values or run flutterfire configure.',
      );
    }

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBMnrT1RYTpUHX1GWaDnRPt4weXu7Je-Kk',
    appId: '1:476959046450:web:e25773733611ffbfc8f52b',
    messagingSenderId: '476959046450',
    projectId: 'eventhub-campus-9a62d',
    authDomain: 'eventhub-campus-9a62d.firebaseapp.com',
    storageBucket: 'eventhub-campus-9a62d.firebasestorage.app',
    measurementId: 'G-XSRKN9NQJT',
  );
}
