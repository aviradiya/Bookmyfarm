# BookMyFarm Customer App

Customer discovery app for Surat wedding farms and party plots.

## Business model
- Farm listings are free. Customers do not pay a subscription or booking commission in this app.
- Farms are visible when `isApproved == true`; no subscription expiry is checked.
- Local showroom and wedding-vendor advertising is served from Firestore `ad_banners`.
- Google Mobile Ads is configured with Google's official Android test application and banner unit IDs. Replace these with production IDs only after the AdMob app is approved and configured.

## Customer app
- Android package: `com.bookmyfarm.app`
- Firebase project: `bookmyfarm-9c4f5`
- Shared Surat areas: Vesu, Dumas Road, Pal - Adajan, Gaurav Path, Mota Varachha, Sarthana - Jakatnala, Kamrej, Katargam, Hazira Road, Anthem Circle, Pasodra Road, Gurukul Road.
- Farm detail includes photos, capacity, amenities, Google Maps, read-only booked dates, Call and WhatsApp inquiry.
- Top custom ads use `ad_banners.position == 'top'`.
- In-feed custom ads use `ad_banners.position == 'in_feed'` and are inserted after each four farm cards.
- Ad clicks increment `clickCount` and record `lastClickedAt`.

## Firestore data contracts

### farms
Customer-visible documents must have `isApproved: true`. Owner-managed documents use `ownerPhone` matching the Firebase Auth phone number. Farm records may include `rent`, `amenities`, `photos`, and `bookedDates` (YYYY-MM-DD strings).

### ad_banners
Required fields:
- `businessName`, `category`, `imageUrl`
- `position`: `top` or `in_feed`
- `isActive`, `startDate` (Timestamp), `expiryDate` (Timestamp)
- Optional `whatsappNumber`, `phone`, `link`
- `clickCount` integer, initialized to 0

Categories: Jewellery, Saree & Bridal, Ladies Wear, Catering, Decor.

## Firebase deployment required
The repository contains `firestore.rules`, `firestore.indexes.json`, and `storage.rules`, but GitHub commits do not publish Firebase rules or indexes automatically. Publish them in Firebase Console / Firebase CLI for project `bookmyfarm-9c4f5`.

1. Firestore Rules: publish `firestore.rules`.
2. Firestore Indexes: deploy `firestore.indexes.json`.
3. Storage Rules: publish `storage.rules`.

The admin and farm-owner apps are separate Android applications and must use package IDs `com.bookmyfarm.admin` and `com.bookmyfarm.owner`, respectively, while connecting to the same Firebase project. Their separate repository locations / Firebase Android app configuration files are not currently present in this repository. Do not treat the Customer app build as a build of those two apps.

## Android build
GitHub Actions builds an ARM64 debug APK on changes to customer source, Firebase rules/indexes, or Android configuration.
