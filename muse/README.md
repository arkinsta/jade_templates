# Muse

Muse is an AI assistant template built only with [Jade UI](https://jadeui.arkinsta.org) components. It runs on web, iOS, Android and macOS, adapts from phone to desktop, and supports light and dark mode.

**[Open the live demo](https://arkinsta.github.io/jade_templates/muse/)**

![Muse on desktop](../screenshots/muse/desktop-light.png)

## What's inside

Conversation history grouped by date, streamed replies with tool calls, charts, tables and sources, reactions and regenerate, and a model picker.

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

This writes desktop and mobile screenshots, in light and dark, to `../screenshots/muse/`.
