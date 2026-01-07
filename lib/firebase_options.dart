// File generated manually based on user provided config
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAG87f-XnnOjXIFuDTk4ga4rTLZR_JiGk4',
    appId: '1:974129704732:web:20dea792107357741e14d9',
    messagingSenderId: '974129704732',
    projectId: 'betonyourself-1f9b9',
    authDomain: 'betonyourself-1f9b9.firebaseapp.com',
    storageBucket: 'betonyourself-1f9b9.firebasestorage.app',
    measurementId: 'G-V3XPFGW3RG',
  );

  // Using the same credentials for Android for now as it often works for simple setups
  // In a real prod app, you'd generate a distinct android app in Firebase console.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAG87f-XnnOjXIFuDTk4ga4rTLZR_JiGk4',
    appId: '1:974129704732:web:20dea792107357741e14d9',
    messagingSenderId: '974129704732',
    projectId: 'betonyourself-1f9b9',
    storageBucket: 'betonyourself-1f9b9.firebasestorage.app',
  );
}
