# RoktoSheba Modernized Flutter App

This zip contains the full uploaded app reorganized into a clean Flutter `lib/` structure with modern Material 3 styling and reusable animated widgets.

## What changed

- Modern color palette and Material 3 theme.
- Animated route transitions in `lib/app/app.dart`.
- Modern rounded header and floating bottom navigation.
- Added reusable animation/widgets in `lib/widgets/app_motion.dart`.
- Fixed the registration `createdAt` bug that prevented reliable Firestore writes.
- Improved `AuthService` so login/register/Google sign-in sync user records into the `users` collection.
- Made notification initialization safer so web service-worker failures do not break app startup.
- Added `web/firebase-messaging-sw.js` to fix the unsupported MIME type issue when the file is actually served from Flutter web.

## Important Firebase note

`lib/firebase_options.dart` is a placeholder because your real generated Firebase config was not included in the upload. Replace it with your real file by running:

```bash
flutterfire configure
```

or copy your existing `firebase_options.dart` into `lib/firebase_options.dart`.

## How to use

```bash
flutter pub get
flutter run
```

For web FCM, replace the config values inside `web/firebase-messaging-sw.js` with your Firebase web config.

## Firebase config updated

The Firebase placeholder values were replaced using the provided Android `google-services.json` data:

- Project ID: `roktosheba-29a8c`
- Project number / sender ID: `207602377162`
- Android package: `com.roktosheba.app`
- Android app ID: `1:207602377162:android:636fc098d7e629724def33`

Note: The provided config is an Android Firebase config. For Flutter web, this package uses the same project/API key values so Firebase Auth can initialize. For production web hosting, add a Web app in Firebase Console and replace the `web` section in `lib/firebase_options.dart` plus `web/firebase-messaging-sw.js` with the generated Web app ID.
