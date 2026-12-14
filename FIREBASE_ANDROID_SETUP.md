# BookMyFarm — Android and Firebase bootstrap

Repository: `aviradiya/Bookmyfarm`  
Flutter app name: `BookMyFarm`  
Android application ID: `com.bookmyfarm.app`

## Current repository state

The Dart application files for Part 1 and Part 2 are present. The repository still needs the generated Android platform folder and Firebase-generated configuration before it can be built or run on an Android device.

Do not create a hand-written `lib/firebase_options.dart` with fake API keys or project IDs. It must be generated for the real Firebase project.

## 1. Generate the Android platform scaffold

Run these commands from the repository root in a Flutter-enabled terminal:

```bash
flutter create --platforms=android --org com.bookmyfarm --project-name bookmyfarm .
```

Confirm that `android/app/build.gradle` (or `android/app/build.gradle.kts`) sets the application ID to:

```gradle
applicationId "com.bookmyfarm.app"
```

If the generated file uses Kotlin DSL, the equivalent is:

```kotlin
applicationId = "com.bookmyfarm.app"
```

Do not change the application ID after registering the Android app in Firebase.

## 2. Register the Android app in Firebase

1. Open https://console.firebase.google.com/
2. Create or open the BookMyFarm Firebase project.
3. Add an Android app with package name `com.bookmyfarm.app`.
4. Download the generated `google-services.json` and put it at `android/app/google-services.json`.
5. In Firebase Authentication, enable **Google** and **Phone** sign-in providers.
6. Create a Cloud Firestore database.

## 3. Generate FlutterFire options

Install and run FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project YOUR_FIREBASE_PROJECT_ID --platforms android
```

This generates `lib/firebase_options.dart`. Keep this generated file in your local working copy and provide it to the build environment through a secure method if you later use CI. Never paste service-account private keys or other secrets into source control.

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
- The production Firestore rules will be added in Part 4 and must validate ownership and admin privileges.
- The Google sign-in provider also needs the correct Android SHA-1/SHA-256 fingerprints registered in Firebase for release builds.
