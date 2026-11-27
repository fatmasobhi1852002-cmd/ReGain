// File generated with Firebase configuration data.
// ignore_for_file: lines_longer_than_80_chars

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
      case TargetPlatform.windows:
        return web;
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDFWSiFQH6lBNz3to4qzby5yFJlAzHSn_U',
    appId: '1:375786108594:web:5ce88801530c08f62b7bab',
    messagingSenderId: '375786108594',
    projectId: 'regain-6a84714f',
    authDomain: 'regain-6a84714f.firebaseapp.com',
    storageBucket: 'regain-6a84714f.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAIgbcvWzfOUwZ8PaZbUlEFZIu7UANGbMU',
    appId: '1:375786108594:android:63886d260c17d5f42b7bab',
    messagingSenderId: '375786108594',
    projectId: 'regain-6a84714f',
    storageBucket: 'regain-6a84714f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCrEWD9Vy8EkmC-I2-3DPgWUYvr6N4YmqE',
    appId: '1:375786108594:ios:9100a7fcdb61cf052b7bab',
    messagingSenderId: '375786108594',
    projectId: 'regain-6a84714f',
    storageBucket: 'regain-6a84714f.firebasestorage.app',
    iosBundleId: 'com.regain.regain',
  );
}
