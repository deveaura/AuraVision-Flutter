# AuraVision Mobile App

A Flutter-based mobile application for security agents to monitor university campus surveillance, detect violations in real-time, and manage incident reports.

## Prerequisites

- **Flutter**: Version 3.29.3 (stable channel)
- **Dart**: Included with Flutter
- **Android SDK**: Configured for Android 6 (API level 23) or higher
- An Android device or emulator running Android 6 or later

## Setup Instructions

1. **Install Dependencies**

   Ensure Flutter is installed and set up correctly. Then, fetch the project dependencies:

   ```bash
   flutter pub get
   ```

2. **Configure Android**

   Verify that your Android SDK is set up and an Android emulator or device is available:

   ```bash
   flutter doctor
   ```

   Ensure the Android toolchain is correctly configured. If using a physical device, enable USB debugging.

## Building the App

To build the app for Android for all versions (arm, arm64, x86_64):

```bash
flutter build apk --release
```

To build the app for Android only for "arm64" systems (a good option for reducing the final APK size):

```bash
flutter build apk --target-platform android-arm64 --split-per-abi
```

The built APK will be located in `build/app/outputs/flutter-apk/app-release.apk`.

## Running Locally

To run the app locally in debug mode on an Android emulator or connected device:

```bash
flutter run -d <device-id>
```

List available devices with:

```bash
flutter devices
```

Replace `<device-id>` with the ID of your emulator or connected device (e.g., `emulator-5554`).

## Flutter Version

This project was developed and tested with:

```
Flutter 3.29.3 • channel stable
```

To verify your Flutter version:

```bash
flutter --version
```

If you need to switch to the exact version:

```bash
flutter version 3.29.3
```

## Notes

- Ensure your system has a stable internet connection for fetching dependencies.
- The app is designed for Android 6 (API level 23) and above.
- For production, distribute the APK via a trusted method (e.g., Google Play Store, internal distribution).