# Mobile API integration

The Flutter package now has a Dio API client, Android secure session storage, and repositories mapped to the NestJS auth and conversation endpoints. Configure the backend URL at build time:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
```

For a physical phone, replace `10.0.2.2` with the development computer's LAN IP. The repositories are integration foundations; the current demo widgets have not yet been migrated to these repositories. Message payloads must be encrypted by the E2EE engine before calling `sendMessage`; this API client does not claim to provide end-to-end encryption itself. Bluetooth/Wi-Fi Direct transport still needs Android-native implementation and physical-device testing.
