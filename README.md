# SIGAP — Mobile App

SIGAP is a campus facility reporting system developed as a team project. This repository contains the Flutter mobile client, which brings the reporting workflow and role-specific interfaces to mobile devices.

## Key features

- Authentication screens and role-based navigation.
- Dashboard and reporting interfaces.
- User profile and notifications.
- Integration with the SIGAP REST API.
- Local data storage using SharedPreferences.

## My contribution

I contributed to the mobile frontend using **Flutter and Dart**, including authentication screens, dashboards, profile and notification screens, and role-specific views. I also worked on API integration with Dio and local storage with SharedPreferences.

## Tech stack

| Technology | Purpose |
| --- | --- |
| Flutter & Dart | Mobile application development |
| Dio | HTTP client and REST API communication |
| SharedPreferences | Local key-value storage |
| image_picker | Image selection |
| Flutter Material | Interface components |

## Project structure

- `lib/` — Dart source code.
- `assets/images/` — image assets.
- `android/` and `ios/` — platform projects.
- `test/` — Flutter test files.
- `pubspec.yaml` — package dependencies and asset configuration.

## Getting started

### Requirements

- Flutter SDK with a Dart version compatible with `pubspec.yaml` (Dart SDK constraint: `^3.13.7`).
- Android Studio or a configured emulator / physical device.
- A running [SIGAP backend](https://github.com/Aryaadr/Sigap_Backend).

```bash
git clone https://github.com/Aryaadr/Sigap_Mobile.git
cd Sigap_Mobile
flutter doctor
flutter pub get
flutter devices
flutter run
```

Configure the API base URL in the mobile app to use the actual backend address and `/v1` prefix. For an Android emulator, the host machine's localhost can usually be reached via `10.0.2.2`; for a physical device, use the host's reachable local network address. Both devices must have network access to the backend.

### Development checks

```bash
flutter analyze
flutter test
```

## Related repositories

- [SIGAP Web Frontend](https://github.com/Aryaadr/Sigap_Frontend)
- [SIGAP Backend](https://github.com/Aryaadr/Sigap_Backend)

This mobile application is part of an academic team project. API-dependent features require a configured backend.
