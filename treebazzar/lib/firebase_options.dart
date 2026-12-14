// File generated for TreeBazzar Firebase project.
// ignore_for_file: type=lint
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
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBOy20CuR6CG8SzGvv3RkhI2A89RGbccvM',
    appId: '1:1044474752430:web:treebazzar_web_app',
    messagingSenderId: '1044474752430',
    projectId: 'treebazzar-f4780',
    authDomain: 'treebazzar-f4780.firebaseapp.com',
    storageBucket: 'treebazzar-f4780.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBOy20CuR6CG8SzGvv3RkhI2A89RGbccvM',
    appId: '1:1044474752430:android:3fe89476d2ac844f79ec3f',
    messagingSenderId: '1044474752430',
    projectId: 'treebazzar-f4780',
    storageBucket: 'treebazzar-f4780.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBOy20CuR6CG8SzGvv3RkhI2A89RGbccvM',
    appId: '1:1044474752430:ios:3fe89476d2ac844f79ec3f',
    messagingSenderId: '1044474752430',
    projectId: 'treebazzar-f4780',
    storageBucket: 'treebazzar-f4780.firebasestorage.app',
  );
}
