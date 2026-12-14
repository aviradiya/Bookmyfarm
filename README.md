# BookMyFarm

Wedding farm and party plot discovery and booking app for Surat, Gujarat.

## Implemented

- Royal Maroon, Royal Gold and Ivory theme
- Firebase Phone / Google authentication with role-based routing
- Customer farm discovery filtered by Surat area
- Farm detail page with photos, capacity, facilities, maps, video, call and WhatsApp links
- Owner farm profile submission and booked-date calendar
- Admin farm approval and one-year subscription activation / renewal
- Firestore Security Rules in `firestore.rules`

## Roles and initial setup

New sign-ins are assigned the `customer` role. Do not allow users to choose or change their own role.

To bootstrap the first administrator, sign in once with the intended admin account, then in Firebase Console open Firestore Database → `users` → that user's document (document ID is the Firebase Auth UID) and change `role` to `admin`. This is a one-time trusted administrator setup. The admin can then assign `owner` to verified farm-owner user documents. Never share admin access.

## Firestore setup

1. Create the Firestore database in the Firebase project.
2. Publish the rules from `firestore.rules` in Firebase Console → Firestore Database → Rules.
3. The `users` collection stores user profiles. The `farms` collection stores farm profiles.
4. Farm owners can create their own unapproved farm records and update profile / booked dates. Only admins can approve farms or set subscription end dates.
5. Customers can read only approved farms whose subscription is still active.

Customer farm listing filters by approval and subscription expiry. Firestore may ask you to create a composite index for the `farms` query; follow the index-creation link shown in the Firebase error if it appears.

## Android build setup still required

The Firebase Android app config is in `android/app/google-services.json` and `lib/firebase_options.dart`. The Android Gradle/platform scaffold is not yet generated. Generate it with Flutter SDK:

```bash
flutter create --platforms=android --org com.bookmyfarm --project-name bookmyfarm .
flutter pub get
flutter analyze
flutter run
```

Configure SHA-1 / SHA-256 in Firebase for Google Sign-In after generating the Android project. APK build and runtime testing have not yet been completed.
