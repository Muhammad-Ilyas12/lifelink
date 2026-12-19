# LifeLink

LifeLink is a Flutter blood donation app that connects people who need blood with willing donors nearby. It is a Final Year Project for the BS Software Engineering program at Islamia College Peshawar.

## Features

- Email/password sign-up with email verification, plus Google Sign-In
- Splash and onboarding screens
- Home dashboard with live statistics and quick actions
- Find nearby donors, filter by blood group, view donor details and call or message them
- Create blood requests and track them in *My Requests*
- Live tracking map (OpenStreetMap through `flutter_map`)
- Real-time chat between users, with new chat and chat detail screens
- In-app notifications, and push notifications through a Cloud Function
- Profile, personal information, donation history, language selection, settings and About screens

## Tech stack

| Area | Technology |
| --- | --- |
| App | Flutter, Dart, Material Design |
| State management | Riverpod (`flutter_riverpod`) |
| Authentication | Firebase Auth, Google Sign-In |
| Database | Cloud Firestore, Firebase Realtime Database (presence) |
| Storage | Firebase Storage |
| Backend logic | Cloud Functions for Firebase (Node.js), in `functions/` |
| Maps and location | `flutter_map`, `latlong2`, `geolocator` |

## Project structure

```
lib/
  core/        constants, theme, router, responsive helpers
  features/    auth, onboarding, splash, home, navigation, donors,
               requests, chats, notifications, profile
  services/    firebase auth, firestore, storage, location, presence, routing
  shared/      reusable widgets (cards, buttons, text fields, tiles, avatars)
functions/     Cloud Function that sends a push notification when a
               notification document is created
```

## Getting started

This repository does **not** contain any Firebase configuration or keys. You need to connect your own Firebase project.

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install), the [Firebase CLI](https://firebase.google.com/docs/cli) and Node.js 24 (for the functions).
2. Clone the repository and fetch the packages:
   ```bash
   git clone https://github.com/<your-username>/lifelink.git
   cd lifelink
   flutter pub get
   ```
3. Create a Firebase project and enable: Authentication (Email/Password and Google), Cloud Firestore, Storage and Realtime Database.
4. Generate the Firebase configuration for your project:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This creates `lib/firebase_options.dart` and `android/app/google-services.json`. Both files are git-ignored. Template files (`*.example`) show the expected structure.
5. For Google Sign-In on Android, add your debug SHA-1 fingerprint to the Android app in the Firebase console.
6. Deploy the Cloud Function (needs the Blaze plan):
   ```bash
   cd functions
   npm install
   firebase use --add
   firebase deploy --only functions
   ```
7. Run the app:
   ```bash
   flutter run
   ```

## Security notes

- Never commit `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, keystores or service account files. They are listed in `.gitignore`.
- Write strict Firestore, Realtime Database and Storage security rules. Do not leave them open (`allow read, write: if true`).
- Restrict your Firebase API keys in Google Cloud Console to your Android package name and SHA-1.

## Screenshots

Add screenshots of the app here.

## License

Educational project. Add a license of your choice before reusing the code.
