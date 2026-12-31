# Contributing to PopSeat

Thanks for your interest in contributing to **PopSeat**!
PopSeat is a free and open source (FOSS) concession ordering application and contributions of all
sizes are welcome.

---

## How to Contribute

1. **Fork the repository** to your GitHub account.
2. **Clone your fork** to your local machine.
3. **Install dependencies and enable the Git hooks**:
   ```bash
   flutter pub get
   git config core.hooksPath .husky
   ```
4. **Create a new branch** for your work:
   ```bash
   git checkout -b feature/your-feature-name
   ```
5. **Make your changes**, following the code style below.
6. **Run the checks** (see [Checks](#checks)).
7. **Commit your changes** with clear and descriptive messages.
8. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```
9. **Create a pull request** from your fork's branch to the `main` branch of the original
   repository.

---

## Good first issues

Issues labelled
[`good first issue`](https://github.com/ASPTechInc/PopSeat/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22)
are small, well-defined tasks. Comment on one to say you're working on it so nobody duplicates the
effort.

---

## Technical Stack

- **Language**: [Dart](https://dart.dev/)
- **Framework**: [Flutter](https://flutter.dev/)
- **Orders**: [`http`](https://pub.dev/packages/http)
- **Showtimes**: [`url_launcher`](https://pub.dev/packages/url_launcher)

See the [project structure in the README](/README.md#project-structure) and the
[developer notes](/docs/DEVELOPER_NOTES.md) for how the code is organised.

---

## Code Style

- **Formatting**: use `dart format`; don't format by hand. Sort imports with `import_sorter`.
- **Material widgets**: import `package:material_ui/material_ui.dart`, not
  `package:flutter/material.dart`, which is deprecated.
- **Colours and text styles**: use the ones in `lib/src/shared/colors.dart` and `styles.dart`.
- **Menu**: product data belongs in `server/pb_hooks/menu.json`.
- **Accessibility**: give icon-only buttons a `tooltip` or `semanticLabel` and don't set fixed
  heights on containers that hold text.
- **FOSS and privacy**: don't add analytics, adverts, Google Play Services, Firebase or any
  closed-source dependency. Discuss new permissions and network requests in an issue first and
  update [PRIVACY_POLICY.md](/PRIVACY_POLICY.md).
- **Pictures and fonts**: only add files with a free licence and record it in
  [REUSE.toml](/REUSE.toml).
- **Keep PRs focused**: small, single-purpose changes are easier to review.

---

## Checks

```bash
dart run import_sorter:main
dart format lib test
flutter analyze
flutter test
reuse lint   # if you added files
```

The Git hooks run most of these before each commit and push and CI runs them on every pull request.

### Tests

| File                          | What it covers                                           |
| ----------------------------- | -------------------------------------------------------- |
| `test/menu_test.dart`         | The sample menu, search and menus from a server          |
| `test/cart_test.dart`         | Quantities, totals and limits                            |
| `test/settings_test.dart`     | Saved settings and checks on server addresses            |
| `test/order_server_test.dart` | Orders and menus, with a fake server and bad replies     |
| `test/backup_test.dart`       | Backups and files that must be refused                   |
| `test/updater_test.dart`      | Updates, with a fake GitHub and changed downloads        |
| `test/markdown_test.dart`     | Reading the documents; the version matches the changelog |
| `test/screens/`               | Every screen and accessibility in both themes            |
| `server/smoke_test.sh`        | A running order server: orders, prices and access        |

`flutter test --coverage` also measures how much of the code the tests run.

Add or update tests when you change behaviour. Tests must not contact the real order service.

---

## Reporting Issues

If you find a bug or have a feature request, please
[open an issue](https://github.com/ASPTechInc/PopSeat/issues) and include:

- a clear title and description
- steps to reproduce (for bugs)
- expected vs actual behaviour
- screenshots, recordings or logs if helpful
- your device, Android version and application version

---

## Pull Request Checklist

- [ ] `flutter analyze` and `flutter test` pass and new behaviour has tests.
- [ ] The code is formatted.
- [ ] You tested the change in the application.
- [ ] No new tracking, proprietary dependency or undiscussed permission.
- [ ] New pictures, fonts and other files have licence information.
- [ ] Your PR description clearly explains the change.

---

## Questions or Help

If you have questions or need help setting up the environment, please open an
[issue](https://github.com/ASPTechInc/PopSeat/issues).
