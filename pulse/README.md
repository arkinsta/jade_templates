# Pulse

Pulse is an analytics dashboard template built only with [Jade UI](https://jadeui.arkinsta.org) components. It runs on web, iOS, Android and macOS, adapts from phone to desktop, and supports light and dark mode.

**[Open the live demo](https://arkinsta.github.io/jade_templates/pulse/)**

![Pulse on desktop](../screenshots/pulse/desktop-light.png)

## What's inside

Overview with revenue and orders charts, traffic sources and top products; orders with filters, sorting, bulk actions and a detail drawer; a customers table; analytics with a conversion funnel; and settings with team management.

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

This writes desktop and mobile screenshots, in light and dark, to `../screenshots/pulse/`.
