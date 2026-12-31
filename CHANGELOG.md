# [v1.0.0](https://github.com/ASPTechInc/PopSeat/tree/v1.0.0) (2026-12-31)

First open-source release of PopSeat, a concession ordering application built with Flutter.

## Features

- **Seat number** - Link an order to a seat.
- **Menu** - Browse popcorn, hot dog and meal combos, sweets and drinks.
- **Search** - Find products by name.
- **Product page** - See the price, set a star rating and choose a quantity.
- **Cart** - Change quantities, remove products and place the order.
- **Your order server** - Set its address in the application to use a cinema's menu, prices and website.
- **Themes** - System, light or dark.
- **Backups** - Save your settings and cart to a `.backup` file and restore them later.
- **Automatic updates** - Turn them on to get new versions from GitHub. Not in the F-Droid version,
  which F-Droid updates.
- **Showtime** - Open the cinema's website in an in-application browser.
- **About** - Read what's new, the privacy policy and the licences inside the application.

## Changes since the 2019 version

- Moved to Dart 3 with null safety, Flutter 3.50 and the current Android and iOS project templates.
- Upgraded `http` and `cupertino_icons` and added `url_launcher` and `material_ui`.
- Removed `flutter_web_browser`, `fluttertoast`, `smooth_star_rating`, `html`, `page_transition`,
  `search_widget` and `rflutter_alert`. They were unused or replaced by `url_launcher` and
  built-in Flutter widgets.
- Renamed the application from Dynamic Cinema to PopSeat.
- Changed the application ID to `com.asptechinc.popseat`. It installs as a new application next to the 2019
  build.
- Fixed checkout, which failed because product types could not be saved.
- Checkout now shows a message when an order is not confirmed. Trying again does not place it twice.
- Fixed the cart total, which ignored quantities. Products now start with a quantity of 1, not 0.
- Showtime opens the cinema's home page, because the old schedule page no longer exists.
- Tapping a product's name in the Sweets and Drinks tabs now opens it.
- Added a private order server, in `server/`. It replaces the public web service, where anyone could
  read orders. Checkout needs a server address.
- Replaced brand names in the sample menu with general ones, such as "Cola".
- The application and the order server now share one menu file.
- Layouts work with large text and buttons are large enough to tap easily.
- Removed unused code.
- Replaced the product photos, background and application icon with Noto Emoji drawings and removed the
  unused icon font and the 2019 build.
- Smaller downloads: GitHub and F-Droid have a separate APK for each processor type.
- Added tests, continuous integration and Git hooks.
