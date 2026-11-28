# SokoKuku 🐔

Offline-first poultry flock, feed conversion, egg tray and vaccination ledger built with **Dart + Flutter**.

## Features
- Flock batches for broiler, layer and kienyeji birds; feed entries, mortality, sample weight and FCR.
- Daily egg harvest ledger for intact 30-egg trays, cracked eggs and rejects.
- Age-based vaccine task tracking with upcoming, due-today, overdue and completed states.
- Local persistence with SharedPreferences; entries can be created while offline.
- Owner/attendant role switch, three visual themes and responsive bottom/rail navigation.
- JSON snapshot export and Android APK release download link.

## Run locally
```bash
flutter pub get
flutter run
```

## Android release
```bash
flutter build apk --release
```
APK: `build/app/outputs/flutter-apk/app-release.apk`

## WebAssembly build
```bash
flutter config --enable-web
flutter build web --wasm --release
```
Deploy the `build/web` directory to Vercel. The included `vercel.json` and `scripts/build_web.sh` install stable Flutter and build the Wasm web target.

## Data and security notes
Data is stored on the device/browser profile and is not synchronized between devices. The role switcher is a local UI privilege mode, not an authentication boundary; add authenticated server-side authorization before multi-user production deployment. Vaccine milestones are editable operational reminders and should be confirmed with a local poultry veterinarian and vaccine product instructions.

## CI
GitHub Actions runs Flutter analysis, tests, a Wasm web build and a release APK build on pushes to `main`. The APK is attached to the rolling `latest` GitHub release.
