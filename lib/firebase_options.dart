import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBkddHI6gLknHU9sVY2_JkUEw5EimQjXzs',
    appId: '1:207602377162:android:636fc098d7e629724def33',
    messagingSenderId: '207602377162',
    projectId: 'roktosheba-29a8c',
    authDomain: 'roktosheba-29a8c.firebaseapp.com',
    storageBucket: 'roktosheba-29a8c.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBkddHI6gLknHU9sVY2_JkUEw5EimQjXzs',
    appId: '1:207602377162:android:636fc098d7e629724def33',
    messagingSenderId: '207602377162',
    projectId: 'roktosheba-29a8c',
    storageBucket: 'roktosheba-29a8c.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBkddHI6gLknHU9sVY2_JkUEw5EimQjXzs',
    appId: '1:207602377162:ios:g0vdutqfps9g8c8vjgllr4rlbltvvvhk',
    messagingSenderId: '207602377162',
    projectId: 'roktosheba-29a8c',
    storageBucket: 'roktosheba-29a8c.firebasestorage.app',
    iosBundleId: 'com.example.roktosheba',
  );

  static const FirebaseOptions macos = ios;
  static const FirebaseOptions windows = web;
  static const FirebaseOptions linux = web;
}
