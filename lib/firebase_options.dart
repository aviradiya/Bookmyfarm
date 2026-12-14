import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for the BookMyFarm Android app.
///
/// Generated from the Firebase project configuration supplied by the owner.
/// Run `flutterfire configure` if additional platforms are added.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'BookMyFarm Firebase is configured for Android only.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'BookMyFarm Firebase is not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB_RDSyuL2mZq1OtZW5kAtNuDn28hy-ePY',
    appId: '1:679906557666:android:4fc36cf3d9f6ac4bc6e8bb',
    messagingSenderId: '679906557666',
    projectId: 'bookmyfarm-9c4f5',
    storageBucket: 'bookmyfarm-9c4f5.firebasestorage.app',
  );
}
