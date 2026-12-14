# BookMyFarm — Android and Firebase bootstrap

Repository: `aviradiya/Bookmyfarm`  
Flutter app name: `BookMyFarm`  
Firebase project ID: `bookmyfarm-9c4f5`  
Android application ID: `com.bookmyfarm.app`

## Current repository state

The Dart application files for Parts 1 and 2 are present. Firebase Android configuration has now been added at:

- `android/app/google-services.json`
- `lib/firebase_options.dart`

The Android Gradle/platform scaffold is still missing. It must be generated with a Flutter SDK before the app can build.

## 1. Generate the Android platform scaffold

Run these commands from the repository root in a Flutter-enabled terminal:

```bash
flutter create --platforms=android --org com.bookmyfarm --project-name bookmyfarm .
```

Confirm that `android/app/build.gradle` (or `android/app/build.gradle.kts`) sets the application ID to:

```gradle
applicationId "com.bookmyfarm.app"
```

If the generated file uses Kotlin DSL, use:

```kotlin
applicationId = "com.bookmyfarm.app"
```

Do not change the application ID after registering the Android app in Firebase. Keep the existing `android/app/google-services.json` file in place after generating the scaffold.

## 2. Firebase configuration already added

The configuration is for Firebase project `bookmyfarm-9c4f5` and Android package `com.bookmyfarm.app`. The JSON was reduced to the matching lowercase package entry; an unrelated duplicate entry with uppercase `Com` was excluded.

If the Firebase Android app is re-registered or its configuration changes, download a fresh `google-services.json` and regenerate Flutter options with:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project bookmyfarm-9c4f5 --platforms android
```

## 3. Firebase Console settings

1. Open https://console.firebase.google.com/project/bookmyfarm-9c4f5
2. In Authentication, enable **Phone** and **Google** sign-in providers.
3. Create a Cloud Firestore database.
4. For Google sign-in, register the Android SHA-1/SHA-256 fingerprints after the Android project has been generated.

Phone sign-in is enabled in the Firebase project, but the Firebase console currently warns that new projects have a limited SMS quota (10/day). This quota may require billing verification/upgrade to increase.

## 4. Resolve dependencies and verify

```bash
flutter pub get
dart format lib
flutter analyze
flutter run
```

## Important security notes

- Do not add permissive Firestore rules such as allowing all reads and writes.
- A user must never be able to change their own `role` to `admin`.
- Production Firestore rules will be added in Part 4 and must validate ownership and admin privileges.
- Firebase client configuration is included for the registered Android app. Never commit service-account private keys or other server credentials.
