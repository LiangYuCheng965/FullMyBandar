// ========================================================
// PLACEHOLDER Firebase Configuration
// ========================================================
// To connect to your own Firebase project:
//   1. Install FlutterFire CLI: dart pub global activate flutterfire_cli
//   2. Run: flutterfire configure
//   3. Replace this file with the generated one
//
// To connect to your friend's Firebase project:
//   Simply replace this file with their firebase_options.dart
// ========================================================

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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // TODO: Replace with your actual Firebase config
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBUrgRUQn10-Mj8ZVNO1C5aET19JJkUoiE',
    appId: '1:605622320756:web:587c3022e0654ad9f49b21',
    messagingSenderId: '605622320756',
    projectId: 'planning-with-ai-f61ff',
    authDomain: 'planning-with-ai-f61ff.firebaseapp.com',
    storageBucket: 'planning-with-ai-f61ff.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD5lWdZFfpqa6NWBQHNAKeU76Ha2h4r0DA',
    appId: '1:605622320756:android:c3f0483eac4aa662f49b21',
    messagingSenderId: '605622320756',
    projectId: 'planning-with-ai-f61ff',
    storageBucket: 'planning-with-ai-f61ff.firebasestorage.app',
  );
}