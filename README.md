# travel_logs_for_mobile

Collaborative travel itinerary app built with Flutter, Firebase Authentication, Cloud Firestore, and Firebase AI Logic with Gemini.

## Current foundation

- Google Sign-In only authentication
- Firestore-backed itinerary storage and sharing
- Owner / editor / viewer role model
- Gemini-based itinerary draft generation
- Explicit interfaces for future navigation scheduling and trip tracking

## Local setup

1. Install Flutter and the Firebase CLIs.
2. Install project packages:

```bash
flutter pub get
```

3. Install Firebase tooling if needed:

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
```

If the binaries are not on your `PATH`, use:

```bash
export PATH="$PATH:/home/unilorn/.local/bin:/home/unilorn/.pub-cache/bin"
```

4. Log into Firebase and connect this app:

```bash
firebase login
flutterfire configure --project=<your-firebase-project-id>
```

5. Enable in the Firebase console:

- Authentication with Google provider
- Cloud Firestore
- Firebase AI Logic

6. Deploy backend config:

```bash
firebase deploy --only firestore
```

## Development commands

```bash
flutter analyze
flutter test
flutter run
```

## Firestore model

- `users/{uid}`: app profile mirror of Firebase Auth
- `user_directory/{uid}`: signed-in invite lookup directory
- `itineraries/{itineraryId}`: trip overview, owner, member ids, role map
- `itineraries/{itineraryId}/members/{uid}`: share metadata
- `itineraries/{itineraryId}/days/{dayId}`: AI-generated daily plan

See [docs/firestore-schema.md](/home/unilorn/Document/travel-logs-for-mobile/travel_logs_for_mobile/docs/firestore-schema.md:1) for the schema design guide and future collection plan.

## Important notes

- Replace `lib/firebase_options.dart` placeholders with real output from `flutterfire configure`.
- Add the generated `google-services.json` and `GoogleService-Info.plist`.
- Android Google Sign-In requires SHA-1 / SHA-256 fingerprints configured in Firebase Auth.
- App Check is not wired yet; add it before production rollout.
