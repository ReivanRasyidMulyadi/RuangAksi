import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAHZce9aB8OzFZZ4YZgHSYIIMvItkOagcw',
    appId: '1:764547976129:web:daa5badcdb965762663d40',
    messagingSenderId: '764547976129',
    projectId: 'ruangaksi',
    authDomain: 'ruangaksi.firebaseapp.com',
    databaseURL: 'https://ruangaksi-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'ruangaksi.firebasestorage.app',
    measurementId: 'G-ZFR7XE7RM7',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAH_6Aqvtv-WgYkzOXYG_roB_peLVG-MXY',
    appId: '1:764547976129:android:2d65643c8b811681663d40',
    messagingSenderId: '764547976129',
    projectId: 'ruangaksi',
    databaseURL: 'https://ruangaksi-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'ruangaksi.firebasestorage.app',
  );
}
