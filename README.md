# D365OS

D365OS is an offline-first Android app for planning daily routines, tracking workouts and nutrition, and reviewing personal progress. It uses Flutter and stores your data locally in SQLite.

## What you can do

- Check today's tasks on **Home** and organize routines in **Plan**.
- Track meals, hydration, sleep, and measurements in **Health**.
- Review trends and open 7-day or 30-day reports from **Progress**.
- Find workouts, recovery, reminders, and settings in **More**.

Manual tracking works without a connected device. You can opt in to read selected data from Android Health Connect. The app keeps its own records locally.

## Run on Android

Use Flutter stable with Dart 3.10 or newer, the Android SDK, and a device or emulator running Android 8.0 (API 26) or newer. The Android project specifies NDK `27.0.12077973`. The initial dependency download needs an internet connection.

From the repository root, run the following commands.

```sh
flutter doctor
flutter pub get
flutter devices
flutter run
```

If multiple devices are connected, run `flutter run -d <device-id>` using the Android device ID from `flutter devices`.

## Development

```sh
flutter analyze
flutter test
flutter build apk --debug
```

The Android configuration uses a sample application ID and debug signing. Configure your own application ID and signing credentials before distributing a release build. Keep databases, backups, and signing keys out of version control.

See the [developer guide](docs/DeveloperGuide.md), [architecture](docs/Architecture.md), [database notes](docs/Database.md), [Health Connect guide](docs/HealthConnectEngine.md), and [security policy](SECURITY.md).

## License

D365OS is proprietary software. Copyright © 2026 Xevyte Technologies. The [original license](LICENSE) sets out the terms for use and redistribution. Third-party dependencies and the bundled [Inter](assets/fonts/Inter-OFL.txt) and [Sora](assets/fonts/Sora-OFL.txt) fonts retain their own licenses.
