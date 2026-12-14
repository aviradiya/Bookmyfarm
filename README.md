# BookMyFarm

Wedding farm and party plot discovery and booking app for Surat, Gujarat.

## Part 1 — Foundation

- Royal Maroon, Royal Gold and Ivory theme
- Surat-area constants
- Firestore-ready user and farm models
- Firebase and booking-related package dependencies

## Next steps

1. Create the Flutter platform scaffold with `flutter create . --org com.bookmyfarm`.
2. Run `flutter pub get`.
3. Configure Firebase for Android package `com.bookmyfarm.app` with FlutterFire CLI.
4. Continue with Part 2 authentication and role-based routing.

A farm is visible to customers only when it is approved and its subscription end date is later than the current date. Firestore Security Rules must enforce role and ownership permissions; never allow a user to grant themselves the admin role.
