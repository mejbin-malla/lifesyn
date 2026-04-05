import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // Returns web configuration by default
    // For native platforms, this will be overridden at runtime
    // by the platform-specific build configuration
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD_test_web_key',
    appId: '1:000000000000:web:test',
    messagingSenderId: '000000000000',
    projectId: 'lifesync-test',
    authDomain: 'lifesync-test.firebaseapp.com',
    databaseURL: 'https://lifesync-test.firebaseio.com',
    storageBucket: 'lifesync-test.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD_test_android_key',
    appId: '1:000000000000:android:test',
    messagingSenderId: '000000000000',
    projectId: 'lifesync-test',
    databaseURL: 'https://lifesync-test.firebaseio.com',
    storageBucket: 'lifesync-test.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD_test_ios_key',
    appId: '1:000000000000:ios:test',
    messagingSenderId: '000000000000',
    projectId: 'lifesync-test',
    databaseURL: 'https://lifesync-test.firebaseio.com',
    storageBucket: 'lifesync-test.appspot.com',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyD_test_macos_key',
    appId: '1:000000000000:macos:test',
    messagingSenderId: '000000000000',
    projectId: 'lifesync-test',
    databaseURL: 'https://lifesync-test.firebaseio.com',
    storageBucket: 'lifesync-test.appspot.com',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyD_test_windows_key',
    appId: '1:000000000000:windows:test',
    messagingSenderId: '000000000000',
    projectId: 'lifesync-test',
    databaseURL: 'https://lifesync-test.firebaseio.com',
    storageBucket: 'lifesync-test.appspot.com',
  );
}
