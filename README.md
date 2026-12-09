# CodeAlpha Flashcard Quiz App

A minimal Flutter flashcard app with light/dark themes and local SQLite persistence.

## Features
- Create, edit and delete flashcards.
- Add categories and search cards.
- Reveal answers by tapping the card.
- Previous and next card navigation.
- Mark cards as known or still learning.
- Progress overview.
- Light, dark and system appearance.
- SQLite storage on the device.

## Requirements
- Flutter SDK
- Android Studio / Android SDK
- Android emulator or Android phone

## Setup
From the project root:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Build APK

```bash
flutter build apk --release
```

APK output:

`build/app/outputs/flutter-apk/app-release.apk`

## Main folders

```text
lib/
├── main.dart
├── database/
│   └── database_helper.dart
├── models/
│   └── flashcard.dart
├── providers/
│   └── flashcard_provider.dart
├── screens/
│   ├── home_screen.dart
│   ├── flashcard_form_screen.dart
│   └── study_screen.dart
└── utils/
    └── app_theme.dart
```

## Notes
Flashcards and mastery status are stored locally in SQLite. Theme preference is stored with SharedPreferences.
