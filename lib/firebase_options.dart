import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions not configured for Windows. Run flutterfire configure.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions not configured for Linux. Run flutterfire configure.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBiYcbLH85OhaGDtx5z5M_W-jvPM-XDMKY',
    appId: '1:1038475937165:android:85f09fa346b0c572e4a9c4',
    messagingSenderId: '1038475937165',
    projectId: 'habit-tracker-c6c5b',
    storageBucket: 'habit-tracker-c6c5b.firebasestorage.app',
  );

  // Placeholder values for other platforms — update if needed
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'your-ios-api-key',
    appId: 'your-ios-app-id',
    messagingSenderId: 'your-sender-id',
    projectId: 'habit-tracker-c6c5b',
    storageBucket: 'habit-tracker-c6c5b.firebasestorage.app',
    iosBundleId: 'com.example.habit_tracker',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'your-macos-api-key',
    appId: 'your-macos-app-id',
    messagingSenderId: 'your-sender-id',
    projectId: 'habit-tracker-c6c5b',
    storageBucket: 'habit-tracker-c6c5b.firebasestorage.app',
    iosBundleId: 'com.example.habit_tracker',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBiYcbLH85OhaGDtx5z5M_W-jvPM-XDMKY',
    appId: '1:1038475937165:android:85f09fa346b0c572e4a9c4',
    messagingSenderId: '1038475937165',
    projectId: 'habit-tracker-c6c5b',
    authDomain: 'habit-tracker-c6c5b.firebaseapp.com',
    storageBucket: 'habit-tracker-c6c5b.firebasestorage.app',
  );
}