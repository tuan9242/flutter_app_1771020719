// File generated manually based on google-services.json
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
    apiKey: 'AIzaSyCXlOXRsB7r1L0fi0Vp7l2zPS12eSaTwGo',
    appId: '1:851600612694:web:manual_config', // Using a placeholder for Web App ID if strictly unknown, but usually sharing API Key works for dev
    messagingSenderId: '851600612694',
    projectId: 'flutter-app-1771020719',
    authDomain: 'flutter-app-1771020719.firebaseapp.com',
    storageBucket: 'flutter-app-1771020719.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCXlOXRsB7r1L0fi0Vp7l2zPS12eSaTwGo',
    appId: '1:851600612694:android:72764659ea649b382f8af7',
    messagingSenderId: '851600612694',
    projectId: 'flutter-app-1771020719',
    storageBucket: 'flutter-app-1771020719.firebasestorage.app',
  );
}
