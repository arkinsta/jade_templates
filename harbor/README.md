# Harbor

Harbor is a CRM template built only with [Jade UI](https://jadeui.arkinsta.org) components. It runs on web, iOS, Android and macOS, adapts from phone to desktop, and supports light and dark mode.

**[Open the live demo](https://arkinsta.github.io/jade_templates/harbor/)**

![Harbor on desktop](../screenshots/harbor/desktop-light.png)

## What's inside

Pipeline metrics and charts, a drag-and-drop deal board with a detail drawer, accounts and contacts tables, and tasks grouped by due date.

All data is sample data held in memory, so you can wire it to your own backend.

## Run it

```sh
flutter pub get
flutter run
```

## Make it yours

- Change the brand colour in `lib/app/settings.dart` (the first accent).
- Replace the sample data in `lib/data/`.
- Screens live in `lib/ui/`, one folder per screen.

## Screenshots

```sh
flutter test test/screenshots_test.dart --dart-define=SCREENSHOTS=true --update-goldens
```

This writes desktop and mobile screenshots, in light and dark, to `../screenshots/harbor/`.
