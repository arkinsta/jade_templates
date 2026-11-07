# Jade UI templates

Seven complete Flutter apps built only with [Jade UI](https://jadeui.arkinsta.org) components. Each one is a standalone project you can copy, run and make your own. They work on web, iOS, Android and macOS, adapt from phone to desktop, and support light and dark mode.

**[Browse the live demos](https://arkinsta.github.io/jade_templates/)**

| Template | What it is | Code | Preview |
| --- | --- | --- | --- |
| [Pulse](https://arkinsta.github.io/jade_templates/pulse/) | Analytics dashboard | [Source](./pulse) | <img src="screenshots/pulse/desktop-light.png" width="360" alt="Pulse"> |
| [Relay](https://arkinsta.github.io/jade_templates/relay/) | Email client | [Source](./relay) | <img src="screenshots/relay/desktop-light.png" width="360" alt="Relay"> |
| [Muse](https://arkinsta.github.io/jade_templates/muse/) | AI assistant | [Source](./muse) | <img src="screenshots/muse/desktop-light.png" width="360" alt="Muse"> |
| [Harbor](https://arkinsta.github.io/jade_templates/harbor/) | CRM | [Source](./harbor) | <img src="screenshots/harbor/desktop-light.png" width="360" alt="Harbor"> |
| [Tally](https://arkinsta.github.io/jade_templates/tally/) | Personal finance app | [Source](./tally) | <img src="screenshots/tally/desktop-light.png" width="360" alt="Tally"> |
| [Loom](https://arkinsta.github.io/jade_templates/loom/) | Online store | [Source](./loom) | <img src="screenshots/loom/desktop-light.png" width="360" alt="Loom"> |
| [Haven](https://arkinsta.github.io/jade_templates/haven/) | Stays booking app | [Source](./haven) | <img src="screenshots/haven/desktop-light.png" width="360" alt="Haven"> |

## Use a template

Copy the folder you want, then run it:

```sh
cd pulse
flutter pub get
flutter run
```

Each template depends on [`jade_ui`](https://pub.dev/packages/jade_ui) from pub.dev and nothing else from this repository.

## Screenshots

`screenshots/` holds desktop and mobile captures of every template in light and dark. Regenerate one with:

```sh
cd pulse
flutter test test/screenshots_test.dart --dart-define=SCREENSHOTS=true --update-goldens
```

## Demos

Every push to `main` builds each template for the web and deploys it to GitHub Pages under `/jade_templates/<name>/`.

## License

BSD 3-Clause. See [LICENSE](LICENSE). Photos in Loom and Haven are loaded from [Unsplash](https://unsplash.com) under the Unsplash License.
