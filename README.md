# Demo For PRAiGO

A small, single-screen hangouts feed built with Flutter and Riverpod. The feed uses in-memory sample data; creating a hangout or joining/leaving one updates it immediately. Hangouts are shown only while their start time is within the next six hours.

Install dependencies:

```sh
flutter pub get
```

Start the app on a target platform:

```sh
# iOS Simulator (requires Xcode)
flutter run -d ios

# Android emulator or connected device
flutter run -d android

# Web in Chrome
flutter run -d chrome
```

Start the iOS Simulator or Android emulator before running. To see available
devices and their IDs, run `flutter devices`; you can pass a listed ID to
`flutter run -d <device-id>`.

Run the tests:

```sh
# Run all tests
flutter test

# Run the hangout creation and joining tests
flutter test test/data/create_hangout_view_model_test.dart
```
