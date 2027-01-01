<a id="top"></a>

# PopSeat

<img alt="Logo" src="assets/icon/appicon.png" width="120" height="120" />

[![Open Source](https://img.shields.io/badge/Open%20Source-MIT%20License-green.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

![Continuous Integration](https://github.com/ASPTechInc/PopSeat/actions/workflows/ci.yml/badge.svg)

## Table of contents

- [Overview](#overview)
- [Features](#features)
- [Future improvements](#future-improvements)
- [Screenshots](#screenshots)
  - [Light theme](#light-theme)
  - [Dark theme](#dark-theme)
- [Project structure](#project-structure)
- [Requirements](#requirements)
- [Running application](#running-application)
  - [Run on an Android phone](#run-on-an-android-phone)
  - [Run on an emulator](#run-on-an-emulator)
- [Running the order server](#running-the-order-server)
- [Testing and formatting](#testing-and-formatting)
- [Build an installable APK](#build-an-installable-apk)
- [Data and privacy](#data-and-privacy)
- [F-Droid metadata](#f-droid-metadata)
- [Contributing and documentation](#contributing-and-documentation)
- [Credits](#credits)
- [Licence](#licence)
- [Support](#support)

---

[Go to bottom](#bottom)

## Overview

PopSeat is a concession ordering application that is built with Flutter. Cinema-goers enter their seat
number, choose food and drinks from the menu and place an order without leaving their seat.

Any cinema can use it: run an [order server](server/README.md) with your menu. Customers then
enter its address in the application. Without a server, the application shows a sample menu. It takes no payments.

Give the repository a star if you like what you see.

---

## Features

- **Seat number**: orders are linked to the seat entered on the first screen
- **Combos**: popcorn, hot dog and meal combos in side-scrolling rows
- **Sweets and Drinks**: a grid of confectionery and a grid of drinks
- **Search**: finds products by name in the whole menu
- **Product page**: a larger picture, the price, the quantity and a star rating, which is not saved or
  sent
- **Cart**: change quantities, remove products, see the total and check out
- **Showtime**: opens the cinema's website in a browser inside the application. The sample menu opens
  [Blender Studio films](https://studio.blender.org/films/)
- **Your order server**: set its address in the application. The menu, prices, currency and website come
  from the server, so a cinema does not need a separate version of the application
- **Themes**: system, light or dark
- **Backups**: save your settings and cart to a `.backup` file and restore them on any phone
- **Automatic updates**: off by default. When you turn it on, the application checks GitHub once a day, checks
  the download and installs it. Builds for F-Droid leave this out, because F-Droid updates applications itself
- **About**: what's new, the privacy policy and the licence are shown inside the application. Only the source
  code and problem reports open in the browser
- **Accessible**: labelled buttons, readable contrast and layouts that work with large text
- **Open source licences**: the application lists the licence of everything it includes
- No account, adverts or analytics

---

## Future improvements

Ideas for later versions. [Contributions](CONTRIBUTING.md) are welcome:

- **Translations**: move the application's text into translation files and invite translators, for example
  through [Weblate](https://weblate.org), which is free software
- **Order status**: tell customers when their order is accepted and on its way
- **Staff application**: a simple screen for staff to see and complete orders, instead of PocketBase's dashboard
- **Scan the seat code**: read the code on the seat with the camera, using a free software scanner
- **Allergens and diets**: show what a product contains and filter the menu
- **Menu pictures and tabs from the server**: let each cinema add pictures and categories
- **Several cinemas**: save more than one order server and switch between them
- **Tablets and landscape**: make better use of wide screens
- **Reproducible builds**: let anyone confirm that a released APK matches the source code
- **iOS**: build and test the application on Apple devices

---

## Screenshots

### Light theme

|                                                   **Seat number**                                                    |                                                 **Combos**                                                 |                                                 **Sweets**                                                 |                                                 **Drinks**                                                 |
| :------------------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------: |
| <img alt="Seat number, light theme" src="assets/screenshots/light-theme/seat-number-screen-light.png" width="200" /> | <img alt="Combos, light theme" src="assets/screenshots/light-theme/combos-screen-light.png" width="200" /> | <img alt="Sweets, light theme" src="assets/screenshots/light-theme/sweets-screen-light.png" width="200" /> | <img alt="Drinks, light theme" src="assets/screenshots/light-theme/drinks-screen-light.png" width="200" /> |

|                                                 **Search**                                                 |                                                 **Product**                                                  |                                                **Cart and checkout**                                                |                                                  **Settings: server, theme, updates**                                                  |
| :--------------------------------------------------------------------------------------------------------: | :----------------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------: |
| <img alt="Search, light theme" src="assets/screenshots/light-theme/search-screen-light.png" width="200" /> | <img alt="Product, light theme" src="assets/screenshots/light-theme/product-screen-light.png" width="200" /> | <img alt="Cart and checkout, light theme" src="assets/screenshots/light-theme/cart-screen-light.png" width="200" /> | <img alt="Settings: server, theme, updates, light theme" src="assets/screenshots/light-theme/settings-screen-light.png" width="200" /> |

|                                                **Backup and About**                                                 |                                                  **What's new**                                                   |                                                 **Privacy policy**                                                  |
| :-----------------------------------------------------------------------------------------------------------------: | :---------------------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------------------: |
| <img alt="Backup and About, light theme" src="assets/screenshots/light-theme/about-screen-light.png" width="200" /> | <img alt="What's new, light theme" src="assets/screenshots/light-theme/whats-new-screen-light.png" width="200" /> | <img alt="Privacy policy, light theme" src="assets/screenshots/light-theme/privacy-screen-light.png" width="200" /> |

### Dark theme

|                                                  **Seat number**                                                  |                                               **Combos**                                                |                                               **Sweets**                                                |                                               **Drinks**                                                |
| :---------------------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------: | :-----------------------------------------------------------------------------------------------------: |
| <img alt="Seat number, dark theme" src="assets/screenshots/dark-theme/seat-number-screen-dark.png" width="200" /> | <img alt="Combos, dark theme" src="assets/screenshots/dark-theme/combos-screen-dark.png" width="200" /> | <img alt="Sweets, dark theme" src="assets/screenshots/dark-theme/sweets-screen-dark.png" width="200" /> | <img alt="Drinks, dark theme" src="assets/screenshots/dark-theme/drinks-screen-dark.png" width="200" /> |

|                                               **Search**                                                |                                                **Product**                                                |                                              **Cart and checkout**                                               |                                                **Settings: server, theme, updates**                                                 |
| :-----------------------------------------------------------------------------------------------------: | :-------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------------: | :---------------------------------------------------------------------------------------------------------------------------------: |
| <img alt="Search, dark theme" src="assets/screenshots/dark-theme/search-screen-dark.png" width="200" /> | <img alt="Product, dark theme" src="assets/screenshots/dark-theme/product-screen-dark.png" width="200" /> | <img alt="Cart and checkout, dark theme" src="assets/screenshots/dark-theme/cart-screen-dark.png" width="200" /> | <img alt="Settings: server, theme, updates, dark theme" src="assets/screenshots/dark-theme/settings-screen-dark.png" width="200" /> |

|                                               **Backup and About**                                               |                                                 **What's new**                                                 |                                                **Privacy policy**                                                |
| :--------------------------------------------------------------------------------------------------------------: | :------------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------------: |
| <img alt="Backup and About, dark theme" src="assets/screenshots/dark-theme/about-screen-dark.png" width="200" /> | <img alt="What's new, dark theme" src="assets/screenshots/dark-theme/whats-new-screen-dark.png" width="200" /> | <img alt="Privacy policy, dark theme" src="assets/screenshots/dark-theme/privacy-screen-dark.png" width="200" /> |

### Retake the screenshots

After changing the interface, run this to replace the screenshots here and in the store listing:

```bash
./scripts/take_screenshots.sh
```

It installs a version of the application with example data on an Android emulator and removes it afterwards.
It needs the Android SDK, Python 3 and Pillow (`python3 -m pip install Pillow`). If a screen is added or
renamed, update the list in [`tool/screenshots_app.dart`](tool/screenshots_app.dart). The pictures for the
store are chosen in [`scripts/screenshots.conf`](scripts/screenshots.conf).

---

## Project structure

```
lib/main.dart                  Application entry point, routes, licences and the current seat number
lib/menu.dart                  Reads and searches the menu
lib/cart.dart                  The chosen products and their quantities
lib/settings.dart              The order server and theme, saved on the device
lib/backup.dart                Saves and restores .backup files
lib/updater/                   Updates from GitHub, left out of F-Droid builds
lib/markdown.dart              Reads the changelog and privacy policy for the application
lib/order_server.dart          Gets the menu from the order server and places orders
lib/router.dart                Route names
lib/src/screens/               Seat number, dashboard, search, product, cart, settings and documents
lib/src/shared/                Product model, themes, text styles and shared widgets
server/                        The order server (PocketBase)
server/pb_hooks/menu.json      The menu, used by the server and as the application's sample
assets/images/                 Product drawings and background
assets/icon/                   Application icon
fonts/                         Poppins and Pacifico
test/                          Widget and unit tests
tool/                          Opens every screen, for the screenshots
scripts/                       Run on Android, start an emulator, take screenshots, FOSS audit
.husky/                        Git pre-commit and pre-push hooks
```

---

## Requirements

- Linux, macOS or Windows
- [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer (includes Dart 3.14)
- JDK 17 and the Android SDK
- An Android phone or emulator
- Any editor with Flutter support, such as VS Code or Android Studio

New to Flutter? Start with [Write your first Flutter application](https://docs.flutter.dev/get-started/codelab),
the [cookbook](https://docs.flutter.dev/cookbook) and the
[documentation](https://docs.flutter.dev/).

---

## Running application

```bash
git clone https://github.com/ASPTechInc/PopSeat.git
cd PopSeat
flutter pub get
```

In VS Code you can then press F5 and pick a launch configuration.

### Run on an Android phone

1. Turn on **USB debugging** in the phone's developer options and connect it.
2. Run:

   ```bash
   flutter run
   ```

### Run on an emulator

```bash
# Uses a connected phone if there is one, otherwise creates and starts an emulator
scripts/run-android.sh
```

---

## Running the order server

Checkout needs the order server in [`server/`](server/README.md). To try it on your computer, with
Docker on Linux:

```bash
docker build --network host -t orders server
docker run --rm --network host orders serve --http=127.0.0.1:8090
```

Then open **Settings** in the application and enter `http://10.0.2.2:8090`, which is how an Android emulator
reaches your computer. On any other machine the server needs HTTPS.

To host it for real orders, with HTTPS, your menu, staff accounts and seat codes, follow
[server/README.md](server/README.md#hosting).

---

## Testing and formatting

```bash
flutter test
flutter test --dart-define=FDROID_BUILD=true # As F-Droid builds it
flutter analyze
dart run import_sorter:main && dart format lib test
```

---

## Build an installable APK

```bash
flutter build apk --debug
```

The APK is written to `build/app/outputs/flutter-apk/app-debug.apk`.

To build the F-Droid version, without the updater and its permissions, add
`--dart-define=FDROID_BUILD=true`.

`flutter build apk --release --split-per-abi` makes a smaller APK for each processor type.

`flutter build apk --release` builds an unsigned APK unless you add a signing key; see
[Releasing the application](docs/DEVELOPER_NOTES.md#releasing-the-application). Pushing a version
tag (e.g. `v1.0.0`) builds a signed APK and app bundle in GitHub Actions and attaches them to a
GitHub release.

To set an [order server](server/README.md) in advance, add its address to any build or run command:
`--dart-define=ORDER_SERVER=https://orders.example.com`. People can still change it in Settings.

---

## Data and privacy

- Checkout sends the seat number, products, quantities and a random code for the order to the
  [order server](server/README.md) set in the application. The code stops an order being placed twice. Only cinema staff can read orders and they are deleted after 24
  hours. Without a server, checkout is off and nothing is sent.
- With a server set, the application also gets the menu from it. The server's address, the theme and
  the update choice are saved on the phone.
- The cart is kept in memory only and is lost when the application closes.
- Automatic updates are off by default. When on, the application contacts GitHub once a day.
- There is no account and the application does not ask for your name or payment details.

See [PRIVACY_POLICY.md](PRIVACY_POLICY.md).

---

## F-Droid metadata

This project includes [Fastlane](https://docs.fastlane.tools/getting-started/android/metadata/)
compatible metadata, so the store listing, descriptions and changelogs are kept in source control.

- Store listing: `fastlane/metadata/android/en-GB/`
- F-Droid build recipe: [`metadata/com.asptechinc.popseat.yml`](metadata/com.asptechinc.popseat.yml)

---

## Contributing and documentation

- [CONTRIBUTING.md](CONTRIBUTING.md): how to set up, check and submit changes
- [docs/DEVELOPER_NOTES.md](docs/DEVELOPER_NOTES.md): architecture, upgrades, releases, application icon
- [CHANGELOG.md](CHANGELOG.md), [SECURITY.md](SECURITY.md), [PRIVACY_POLICY.md](PRIVACY_POLICY.md),
  [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)
- [Other FOSS projects](docs/FOSS_PROJECTS.md) by the same developer

---

## Credits

- PopSeat began in 2019 from [Fryo](https://github.com/ahkohd/FlutterGrocery-ShoppingAppUI) by Victor
  Aremu (MIT licence, Copyright (c) 2010-2019 Victor Aremu). The application has been rewritten since then.
- Fonts: [Poppins](https://fonts.google.com/specimen/Poppins) and
  [Pacifico](https://fonts.google.com/specimen/Pacifico) (SIL Open Font Licence 1.1).
- Product drawings, background and application icon: made from
  [Noto Emoji](https://github.com/googlefonts/noto-emoji) by Google (Apache Licence 2.0).
- Order server: built on [PocketBase](https://pocketbase.io) (MIT).

---

## Licence

The source code is released under the [MIT Licence](LICENSE).

The project follows the [REUSE specification](https://reuse.software): see
[REUSE.toml](REUSE.toml) for files with other licences. The drawings are under the
Apache Licence 2.0 and the fonts under the SIL Open Font Licence 1.1. Brand names and logos belong to their owners.

---

## Support

Developed by [**ASPTechnologies Incorporation**](https://github.com/ASPTechInc 'GitHub ASPTechInc').
If you find PopSeat useful, consider
[supporting the developer](https://www.buymeacoffee.com/asptechinc).

[!["Buy Me A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://buymeacoffee.com/asptechinc)

[Back to top](#top)

<a id="bottom"></a>
