# Session 37: Cloud Storage for Firebase

**Goal:** Order photos done properly: shrink on the device, upload with progress, upload first then link, private downloads, and storage rules that stop the 2 GB video.

Slides: deck 37. Both apps: `flutter/` and `android/`, each with `starter/` and `solution/`.
Each starter is session 36's solution.

## Run it

```bash
# Terminal 1: the backend (see ../README.md for setup)
cd ../backend && npm run emulators
# Terminal 2: seed users and orders
cd ../backend && npm run seed

# Flutter
cd flutter/solution && flutter test && flutter run
# Android: open android/solution in Android Studio, run the debug build
cd android/solution && ./gradlew testDebugUnitTest
```

## Exercise (from the deck)

1. Pick and shrink: 1600 px, JPEG quality 80.
2. Upload with progress to `users/{uid}/orders/{orderId}/{photoId}.jpg`.
3. Link the path to the order with `arrayUnion`, after the upload.
4. Show cached thumbnails, downloaded with the rules checked.
5. Storage rules and tests: owner, size, type (`../backend/storage.rules`).

**You're done when** a 12 MB camera photo uploads as under 500 KB, and the rules tests reject a 6 MB file and someone else's folder.

## What's in the solution

| File | What it shows |
|---|---|
| flutter: `lib/photos/photo_service.dart` | Pick (shrinks), upload, link, cached `getData` |
| android: `photos/PhotoShrinker.kt` | Decode small with `ImageDecoder`, re-encode JPEG (drops GPS) |
| android: `photos/PhotoRepository.kt` | Upload progress as a `callbackFlow` |
| backend: `storage.rules` | Owner from the path, size, type, and a cross-service order check |
| backend: `firestore.rules` → `ownerAddsPhoto()` | Owners may add photos, never remove them |

## Check yourself

- Why upload first, then link?
- Why is a download URL a key, not just an address?
