// File generated manually for Firebase Web configuration.
// Replace the values below with your actual Firebase project config.
//
// You can find these values in the Firebase Console:
// Project Settings > General > Your apps > Web app > Firebase SDK snippet > Config
//
// IMPORTANT: Update these values with your real Firebase credentials!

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
        return web; // Fallback to web config
      case TargetPlatform.iOS:
        return web; // Fallback to web config
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ╔═══════════════════════════════════════════════════════════╗
  // ║  REPLACE THESE VALUES WITH YOUR FIREBASE PROJECT CONFIG  ║
  // ╚═══════════════════════════════════════════════════════════╝
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAAzUd5wXBDz25IAWOG-Oa-JmuJY_TDGQw',
    appId: '1:131721163165:web:98204a96d66b5fa363bf74',
    messagingSenderId: '131721163165',
    projectId: 'bitaquati',
    authDomain: 'bitaquati.firebaseapp.com',
    storageBucket: 'bitaquati.firebasestorage.app',
  );
}
