# NEXUS Messenger

Android-first messaging platform with Internet, Bluetooth and Wi-Fi Direct communication.

## Repository layout
- `mobile/`: Flutter application and Android-native Kotlin integration.
- `backend/`: NestJS modular monolith and Prisma schema.
- `shared/`: protocol and API contracts.
- `infrastructure/`: local development services.
- `docs/`: architecture and implementation decisions.

## Prerequisites
- Node.js 20 LTS or newer
- npm 10+
- Flutter stable (Dart version compatible with installed Flutter)
- Android Studio + Android SDK
- Docker Desktop or Docker Engine with Compose

## Local backend setup
1. Copy `.env.example` to `backend/.env` and adjust values.
2. Start PostgreSQL: `docker compose up -d postgres`
3. `cd backend && npm install`
4. `npx prisma generate`
5. `npx prisma migrate dev --name init`
6. `npm run start:dev`

Backend listens on `http://localhost:3000`.

## Mobile setup
The `mobile/` directory is a Flutter package. From that directory run:
`flutter pub get`
`flutter run`

For a real Android device, set the API base URL to the development machine's LAN IP; `localhost` on a phone means the phone itself.

## Current status
This is a foundation scaffold, not a production-ready messenger. Internet messaging, cryptographic protocol integration, Bluetooth, Wi-Fi Direct, QR pairing and synchronization are intentionally implemented in later milestones and must be tested on physical devices.

## Mobile UI milestone (initial implementation)

The Flutter client now includes an Arabic RTL welcome/profile-entry screen, a tabbed home shell (chats, contacts, calls, profile), chat previews, and a local in-memory chat interaction for UI demonstration. This is a frontend milestone only: it does not yet authenticate against the NestJS API, persist messages, deliver messages to another device, or implement Bluetooth/Wi-Fi Direct transport. Do not treat demo messages as delivered messages.

To prepare the Android wrapper from `mobile/` when Flutter and the Android SDK are installed:

```bash
cd mobile
flutter create --platforms=android .
flutter pub get
flutter run
```

## Build an Android APK with GitHub Actions

1. Push the repository to GitHub (the workflow must be at `.github/workflows/android-apk.yml` in the repository root).
2. Open **Actions → Build NEXUS Android APK → Run workflow**.
3. Wait for the workflow to finish. It runs Flutter analysis and tests before building the debug APK.
4. Download `nexus-messenger-debug-apk` from the workflow run's **Artifacts** section.

The generated APK is a development build of the current UI milestone. It is not a production messenger release: authentication, server delivery, local peer discovery, and end-to-end security still require implementation and device testing.


## API wiring update

The mobile package now includes a Dio client, Android secure token storage using flutter_secure_storage, and repositories for registration/login/session lookup, conversation listing, direct-conversation creation, message history, and message submission. Configure `API_BASE_URL` with `--dart-define`. These repositories are not yet connected to every demo screen; UI migration and live two-device validation remain required. The direct Bluetooth/Wi-Fi Direct transports are not represented as complete.


## Build an APK without running Flutter tests

The GitHub Actions workflow `.github/workflows/android-apk.yml` builds a **debug APK** directly. It intentionally skips `flutter analyze` and `flutter test`, as requested. It still runs `flutter pub get` and `flutter build apk --debug`; a successful build is not guaranteed until GitHub Actions completes.

To obtain the APK: upload/push this repository to GitHub, open **Actions → Build NEXUS Android APK → Run workflow**, then download the artifact named **NEXUS-Messenger-debug-APK**. The APK is a development build and does not mean the backend, real-time delivery, end-to-end encryption, Bluetooth, or Wi-Fi Direct are production-complete.
