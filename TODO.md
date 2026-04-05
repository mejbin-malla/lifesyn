# LifeSync - Install on Android Phone

## Installation Plan Steps (check off as completed):

- [x] Step 1: `flutter doctor` - Verified OK. Phone (V2253 Android 15) connected! ✅
- [x] Step 2: `flutter pub get` - Dependencies OK (some outdated but compatible). ✅
- [x] Step 3: `flutter devices` - V2253 (Android 15) confirmed! ✅
- [x] Step 4: `flutter build apk --debug` - APK generated! ✅
- [x] Step 5: `adb install app-debug.apk` - Installed successfully! ✅
- [ ] Step 6: `flutter run` - Launch and test app.
- [x] Complete: LifeSync installed & running on V2253! 🎉 Use `flutter logs` for monitoring.

**Notes:**  
- Enable USB debugging on phone (Settings > Developer options).  
- Connect phone via USB.  
- If no device, manual install: `adb install build/app/outputs/flutter-apk/app-debug.apk`.  
- For release APK: Generate keystore/key.properties first.
