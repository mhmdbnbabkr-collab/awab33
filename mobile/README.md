# NEXUS Android client

Flutter Android client for NEXUS Messenger. The current milestone provides an Arabic RTL UI prototype with welcome/profile entry, chat list, chat preview, contacts, calls, and profile screens. Chat data is currently demo/in-memory data only.

## Run locally

Prerequisites: Flutter stable, Android SDK, and an Android device or emulator.

```bash
flutter create --platforms=android --org com.nexus .
flutter pub get
flutter analyze
flutter test
flutter run
```

If the Android platform wrapper already exists, do not regenerate it unless necessary. Keep the NEXUS Kotlin integration sources under `android/app/src/main/kotlin/com/nexus/messenger/` when generating or updating the wrapper.

## Build APK

```bash
flutter build apk --debug
```

The output is `build/app/outputs/flutter-apk/app-debug.apk`.

## Current limitations

The welcome screen currently accepts a display name and phone number locally; it does not create a server account. Chat previews and outgoing bubbles are in-memory demonstrations, not messages delivered to another device. Contacts, calls, Bluetooth, Wi-Fi Direct, and end-to-end encryption are not yet integrated into the UI flow. Do not use this prototype for sensitive communication.

## Automated GitHub build

The repository workflow `.github/workflows/android-apk.yml` runs dependency
resolution, static analysis, widget/unit tests, and creates both debug and
release APKs. Start it from GitHub: **Actions → Build NEXUS Android APK → Run
workflow**. Download the `nexus-messenger-apks` artifact after the run succeeds.
The release APK is currently an unsigned test build; production distribution
requires configuring a signing key through GitHub Actions secrets.

## Authentication wiring (Integration 09)

The welcome screen now uses the real NestJS authentication endpoints instead of
navigating into the app with local-only form values. Registration and login use
`AuthRepository`; access/refresh tokens and the device id are stored through
Android secure storage. Configure the backend URL at build time:

```bash
flutter run --dart-define=API_BASE_URL=https://YOUR_HOST/api/v1
```

For an Android emulator talking to a backend on the development computer, the
default `http://10.0.2.2:3000/api/v1` remains in effect. A physical phone must
use a reachable LAN address or HTTPS hostname. The account API requires a
password of at least 8 characters. Registration currently uses the phone digits
as the initial username; users should choose a unique phone/username pair.

The chat list and chat bubbles are still preview data at this stage. They are
not represented as delivered server messages; conversation IDs, message history,
end-to-end encryption and offline peer transport must be wired and tested in a
subsequent integration before claiming live messaging is complete.
