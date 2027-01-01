# Developer notes

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Useful commands for developers](#useful-commands-for-developers)
- [Git hooks](#git-hooks)
- [Using a different GitHub account from VS Code](#using-a-different-github-account-from-vs-code)
- [Upgrading dependencies](#upgrading-dependencies)
- [FOSS status](#foss-status)
- [Updates from GitHub](#updates-from-github)
- [Backup files](#backup-files)
- [Order server security](#order-server-security)
- [Publishing on F-Droid](#publishing-on-f-droid)
- [Updating application version notes](#updating-application-version-notes)
- [Releasing the application](#releasing-the-application)
- [Application icon](#application-icon)
  - [Generating the icon](#generating-the-icon)
  - [Adaptive icon safe zone](#adaptive-icon-safe-zone)
  - [Using GIMP to resize the logo](#using-gimp-to-resize-the-logo)
- [Testing GitHub workflows locally](#testing-github-workflows-locally)
- [Stop tracking files in Git](#stop-tracking-files-in-git)
- [Convert MP4 to GIF](#convert-mp4-to-gif)

---

## Overview

This document describes how PopSeat is put together and the day-to-day tasks needed to work
on and release it. It complements the [README](/README.md) and [CONTRIBUTING](/CONTRIBUTING.md).

PopSeat is a **Flutter** application written in **Dart**. Android is the main platform. The iOS
project uses the current Flutter template, but it needs a Mac to build and has not been tested.

---

## Architecture

| File                                 | Responsibility                                                  |
| ------------------------------------ | --------------------------------------------------------------- |
| `lib/main.dart`                      | `MyApp`: themes, routes, licences; the global `seatNumber`      |
| `lib/menu.dart`                      | `Menu`: parsing and search; the menu in use                     |
| `lib/cart.dart`                      | `Cart`: one line per product, kept in memory                    |
| `lib/settings.dart`                  | `Settings`: order server and theme, saved on the device         |
| `lib/order_server.dart`              | `OrderServer`: gets the menu and places orders                  |
| `lib/config.dart`                    | Name, version, repository and the F-Droid build flag            |
| `lib/backup.dart`                    | `Backup`: writes and reads `.backup` files                      |
| `lib/markdown.dart`                  | Reads the changelog and privacy policy shown in the application |
| `lib/updater/`                       | `Updater`: updates from GitHub, not in F-Droid builds           |
| `lib/src/screens/home_page.dart`     | Asks for the seat number                                        |
| `lib/src/screens/dashboard.dart`     | Combos, Sweets and Drinks tabs; Showtime opens the browser      |
| `lib/src/screens/search.dart`        | Finds products by name                                          |
| `lib/src/screens/product_page.dart`  | One product: rating, quantity, Add to Cart                      |
| `lib/src/screens/cart.dart`          | Quantities, total and checkout                                  |
| `lib/src/screens/settings_page.dart` | Order server, theme and information about the application       |

- **Changing the menu**: edit `server/pb_hooks/menu.json`. The application includes the same file as its sample
  menu. Names must be unique because the server and Hero animations use them; a test checks this.
- **Product drawings**: `scripts/menu_images.py` builds `assets/images/` from Noto Emoji. Add a
  combination there, run it and use its name in `menu.json`.
- **Orders**: `OrderServer.placeOrder` sends the seat, product names and quantities to the server set in
  the application. `--dart-define=ORDER_SERVER=...` sets a first value. See the
  [server's README](/server/README.md).
- **New assets**: add their licence to `REUSE.toml` and to `bundledLicences` in `main.dart` so that
  the application shows it.

---

## Useful commands for developers

| Command                       | What it does                                  |
| ----------------------------- | --------------------------------------------- |
| `flutter run`                 | Run on the connected device                   |
| `scripts/run-android.sh`      | Run on a phone or start an emulator if none   |
| `flutter test`                | Run the tests                                 |
| `flutter analyze`             | Static analysis                               |
| `dart run import_sorter:main` | Sort imports                                  |
| `dart format lib test`        | Format the code                               |
| `flutter pub outdated`        | List packages with newer versions             |
| `flutter build apk --debug`   | Build an APK you can install                  |
| `scripts/foss_audit.sh`       | Check dependencies for proprietary code       |
| `reuse lint`                  | Check that every file has licence information |

---

## Git hooks

The hooks are plain shell scripts in `.husky/`, so Node.js is not needed. Enable them once per clone:

```bash
git config core.hooksPath .husky
```

- **pre-commit** checks the formatting of the staged Dart files and runs `flutter analyze`.
- **pre-push** checks the formatting, runs `flutter analyze` and runs all the tests.

In an emergency, skip them with `--no-verify`; CI still runs every check.

---

## Using a different GitHub account from VS Code

The GitHub CLI (`gh`) and VS Code store their logins separately, so `gh` and Git can use one account while VS Code
stays signed in to another.

1. In your browser, sign in to GitHub as the account that has access to this repository. Then log in with `gh` and make
   Git use that login:

   ```bash
   gh auth login --hostname github.com --git-protocol https --web
   gh auth setup-git
   ```

2. Check the account. The remote should start with `https://github.com/`; with `git@github.com:`, your SSH key decides
   the account instead.

   ```bash
   gh auth status
   git remote -v
   ```

3. Set the commit author for this repository only, because logging in does not change it:

   ```bash
   git config user.name "Your Name"
   git config user.email "you@example.com"
   ```

If Git still uses the wrong account:

- **VS Code supplies a separate login:** add these to your VS Code _user_ settings (not `.vscode/`) and open a new
  terminal. Extensions stay signed in.

  ```json
  "github.gitAuthentication": false,
  "git.terminalAuthentication": false
  ```

- **A token overrides `gh`:** if `gh auth status` mentions `GH_TOKEN` or `GITHUB_TOKEN`, run
  `unset GH_TOKEN GITHUB_TOKEN` and remove it from your shell's startup file.
- **`gh` has several accounts:** choose one with `gh auth switch --user USERNAME`.

---

## Upgrading dependencies

```bash
flutter pub outdated
flutter pub upgrade --major-versions
flutter analyze && flutter test
```

The project uses Flutter 3.50.4. When you change it, update the version in all of these:

- `.github/workflows/ci.yml`, `codeql.yml`, `foss_audit.yml` and `release.yml`
- `metadata/com.asptechinc.popseat.yml`

The Android Gradle Plugin and Kotlin versions are in `android/settings.gradle.kts` and the Gradle
version is in `android/gradle/wrapper/gradle-wrapper.properties`.

---

## FOSS status

The code, packages, fonts and pictures are all free software or freely licensed. Builds for F-Droid
also leave out the updater; see [Updates from GitHub](#updates-from-github).

For new pictures, accept CC0, public domain, CC BY, CC BY-SA or Apache 2.0 and record them in
[REUSE.toml](/REUSE.toml). Avoid NC and ND licences, Unsplash, Pexels, Pixabay and pictures of brands.

---

## Updates from GitHub

The application can update itself from this repository's GitHub releases. It is off until the user turns it on.
`lib/updater/` finds and downloads the newest APK for the phone's processor, compares its SHA-256 checksum with the one GitHub
calculated and hands it to Android's installer. Android accepts only an APK signed with the same key.

F-Droid does not allow applications to update themselves, so this flag leaves the feature out:

```bash
flutter build apk --release --dart-define=FDROID_BUILD=true
```

| Part                               | GitHub build                 | F-Droid build           |
| ---------------------------------- | ---------------------------- | ----------------------- |
| Settings and Dart code             | `lib/updater/`               | Removed                 |
| Native code (`android/app/src/`)   | `github/kotlin/`             | `fdroid/kotlin/`, empty |
| Permission to install applications | `github/AndroidManifest.xml` | None                    |

The F-Droid recipe and the app bundle for stores use the flag. The APK on GitHub does not.

---

## Backup files

A `.backup` file is JSON:

| Key           | Value                                                                        |
| ------------- | ---------------------------------------------------------------------------- |
| `format`      | `popseat-backup`                                                             |
| `version`     | `1`. Raise it when older versions of the application could not read the file |
| `createdAt`   | Date and time, UTC                                                           |
| `orderServer` | Address or empty                                                             |
| `theme`       | `system`, `light` or `dark`                                                  |
| `cart`        | List of `name`, `price`, `image` and `quantity`                              |

`Backup.restore` checks the whole file before it changes anything.

---

## Order server security

When you host the [order server](/server/README.md):

- **Use seat codes**: without `SEAT_SECRET`, anyone who knows the server address can send fake orders
  to any seat. See [Seat codes](/server/README.md#seat-codes).
- **Protect the admin page**: it is open to the internet at `/_/`, so use a long, unique password.

How the server handles orders:

- **Repeated orders**: the application gives each order a random `key` (`Cart.orderKey`) and keeps it until the
  cart or seat changes. The server saves each key once and answers a repeat with the first order.
- **Limits**: each seat can place 5 new orders a minute (`MAX_PER_SEAT` in `server/pb_hooks/orders.js`).
  The limit for each IP address is higher, 120, because customers on one Wi-Fi can share an address.

---

## Publishing on F-Droid

1. Resolve the points in [FOSS status](#foss-status).
2. Keep the store text in `fastlane/metadata/android/en-GB/` up to date.
3. Update [`metadata/com.asptechinc.popseat.yml`](/metadata/com.asptechinc.popseat.yml)
   with the new version and tag.
4. Check it with `fdroid lint com.asptechinc.popseat`.
5. Copy the recipe to a fork of [fdroiddata](https://gitlab.com/fdroid/fdroiddata) and open a merge
   request.

---

## Updating application version notes

1. Add an entry to the top of [CHANGELOG.md](/CHANGELOG.md), with the release date in the heading:
   `# [v1.0.0](link) (2026-12-31)`.
2. In [pubspec.yaml](/pubspec.yaml), increase both parts of `version: 1.0.0+1`: the version name
   before the `+` and the version code after it. Use the same version name in
   [lib/config.dart](/lib/config.dart).
3. Each processor type has a separate APK and version code: `+2` becomes 21, 22 and 23 (see
   `abiVersionCodes` in `android/app/build.gradle.kts`). Add the same changelog, up to 500 characters,
   for each of them in `fastlane/metadata/android/en-GB/changelogs/`: `21.txt`, `22.txt` and `23.txt`.

---

## Releasing the application

The [release.yml](/.github/workflows/release.yml) workflow builds, signs and publishes the APK and
app bundle when a version tag is pushed.

### Create a keystore file

> Replace `keystore.jks` and `key-alias` with your desired values. Keep the keystore and its
> passwords safe; you need the same key for every future update.

```bash
keytool -genkeypair \
  -v \
  -keystore keystore.jks \
  -alias key-alias \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000
```

### Encode the keystore file

The workflow decodes this value back into a keystore on the runner.

```bash
base64 -i keystore.jks | tr -d '\n' > keystore.base64
```

### Sign a build on your computer

Put the keystore in `android/app/` and create `android/app/keystore.properties`. Git ignores both.

```properties
storeFile=keystore.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=YOUR_KEY_ALIAS
keyPassword=YOUR_KEY_PASSWORD
```

Without this file, release builds are unsigned.

### Create environment secrets in the GitHub repository

In **Settings --> Environments**, create an environment called `release` and add these secrets to it. Do
not add them as repository secrets because the approval described in the next section only protects
secrets stored in the `release` environment.

```txt
KEYSTORE_FILE_NAME # e.g. keystore.jks
KEYSTORE_CONTENT   # contents of keystore.base64
KEYSTORE_PASSWORD
KEY_ALIAS
KEY_PASSWORD
```

### Require approval for each release

With this, the signing key cannot be used until a reviewer agrees, even if someone manages to push a tag. In
**Settings --> Environments --> release**:

1. Tick **Required reviewers**, add yourself (and anyone else who may approve) and save.
2. Leave **Prevent self-review** off if you are the only maintainer. Otherwise, you could not approve your
   releases.
3. Untick **Allow administrators to bypass configured protection rules**.
4. Under **Deployment branches and tags**, choose **Selected branches and tags** and add a tag rule `v*`.

After you push a version tag, the workflow stops at **Waiting for review**. Open it under **Actions**,
check that the tag and commit are yours, then choose **Review deployments --> release --> Approve and
deploy**.

### Create an application release

First update the version in `pubspec.yaml` and `lib/config.dart` and add it to the top of
`CHANGELOG.md`, which the application shows under **What's new**. A test checks that they match.

The tag must point at a commit on `main`. Pushing it releases the application and publishes the
[order server](/server/README.md) image. Ordinary pushes publish nothing.

```bash
git checkout main
git tag v1.0.0
git push origin v1.0.0
```

#### Rebuild an existing tag

> Replace v1.0.0 with the actual tag version. Make sure all commits have been pushed to GitHub
> first so that the tag includes the latest changes.

If there are new commits on `main` since the tag was created, move the tag to the latest commit:

```bash
git tag -f v1.0.0 && git push origin v1.0.0 --force
```

If the tag already points at the latest commit, the force push does nothing ("Everything
up-to-date") and the release workflow does not run. Delete the tag on GitHub and push it again
instead, so GitHub sees a new tag:

```bash
git push origin :refs/tags/v1.0.0
git tag -f v1.0.0
git push origin v1.0.0
```

The existing GitHub release for the tag is updated with the new build; you do not need to delete
it first.

---

## Application icon

### Generating the icon

The launcher icons are generated from `assets/icon/appicon.png` by
[icons_launcher](https://pub.dev/packages/icons_launcher), which is configured in `pubspec.yaml`:

```bash
dart run icons_launcher:create
```

For an adaptive icon, add a foreground picture and background colour under `android:`

```yaml
icons_launcher:
  image_path: 'assets/icon/appicon.png'
  platforms:
    android:
      enable: true
      adaptive_background_color: '#018EDB'
      adaptive_foreground_image: 'assets/images/ic_launcher_foreground.png'
```

### Adaptive icon safe zone

Android launchers apply their mask to adaptive icons:

```text
       square
    ┌───────────┐
    │           │
    │   LOGO    │
    │           │
    └───────────┘

       circle
       ╭───────╮
      /         \
     |   LOGO    |
      \         /
       ╰───────╯

    rounded square
    ╭───────────╮
    │           │
    │   LOGO    │
    │           │
    ╰───────────╯
```

Keep the important part of the logo within roughly the central two-thirds of the canvas (about
680 × 680 of a 1024 × 1024 image or 350 × 350 of a 512 × 512 one) so that no mask cuts it off.
The steps below work for any canvas size.

### Using GIMP to resize the logo

A 512×512 size logo or of any other size can be resized with GIMP while keeping the canvas at
512×512 while making the actual logo smaller by adding transparent padding around it. It can be
done using GIMP.

#### Expected result

Start with:

```text
512 × 512 PNG
┌──────────────────────────────┐
│                              │
│      ██████████████████      │
│      ██████████████████      │
│      ██████████████████      │
│                              │
└──────────────────────────────┘
```

Make it something like:

```text
512 × 512 PNG
┌──────────────────────────────┐
│                              │
│                              │
│          ████████            │
│          ████████            │
│          ████████            │
│                              │
│                              │
└──────────────────────────────┘
```

The area around the logo remains **transparent**.

Then Android puts that foreground over the background colour.

#### Step 1. Open your logo in GIMP

In GIMP:

**File --> Open**

Select your 512×512 PNG.

First check:

**Image --> Image Properties**

You should see:

```text
Width: 512 px
Height: 512 px
```

---

#### Step 2. Make sure the image has transparency

Look at the Layers panel.

Right-click your logo layer.

If you see:

**Add Alpha Channel**

click it.

If you instead see:

**Remove Alpha Channel**

then the layer already has transparency.

---

#### Step 3. Duplicate the original layer

Before changing anything, duplicate the layer to have a backup if anything goes wrong:

**Layer --> Duplicate Layer**

You'll now have something like:

```text
Layers
────────────────────
Logo copy       ← work on this
Logo            ← original backup
────────────────────
```

You can hide the original layer by clicking its eye icon.

---

#### Step 4. Scale the logo itself using Layer

Select the logo layer and use:

**Layer --> Scale Layer**

You'll get a dialogue.

If your current logo layer is 512×512, you can change it to something smaller.
350 px x 350 px is the recommended resize option.

For example:

```text
Width: 350 px
Height: 350 px
```

Make sure the **chain/link icon is locked**, so the aspect ratio stays correct.

Then click:

**Scale**

Now your logo layer is 350×350.

---

#### Step 5. Centre the smaller logo

Use:

**Layer --> Layer to Image Size**

This makes the layer's canvas 512×512 again while preserving the smaller logo.

Then use:

**Alignment Tool**

or manually position the logo in the centre.

An easier method in recent GIMP versions is:

**Tools --> Transform Tools --> Align**

Select the logo layer and align it:

```text
Horizontal: Centre
Vertical: Centre
```

You want:

```text
512 × 512 canvas

┌──────────────────────────────┐
│                              │
│                              │
│           ██████             │
│          ████████            │
│           ██████             │
│                              │
│                              │
└──────────────────────────────┘
```

---

#### Step 6. Alternatively, use GIMP's Scale Tool

Select the **Scale Tool**:

**Tools --> Transform Tools --> Scale**

Then click on your logo.

You can interactively shrink it.

For example, start with:

```text
512 × 512
```

and experiment with:

```text
400 × 400
350 × 350
300 × 300
```

until the visual size looks right.

Remember: **the actual logo doesn't necessarily need to be a particular pixel size**. What matters
is how large it appears once Android applies its launcher mask.

---

#### Step 7. Important: Don't make the white background part of the PNG

This is particularly important for adaptive icons.

Your final foreground PNG should look like:

```text
ic_launcher_foreground.png

512 × 512

┌──────────────────────────────┐
│                              │
│                              │
│           YOUR               │
│           LOGO               │
│                              │
│                              │
└──────────────────────────────┘

       transparent
```

**Not:**

```text
┌──────────────────────────────┐
│            WHITE             │
│                              │
│           LOGO               │
│                              │
│            WHITE             │
└──────────────────────────────┘
```

The background colour is set with `adaptive_background_color`.

---

#### Step 8. Export it from GIMP

Once you're happy with the size:

**File --> Export As**

Name it:

```text
ic_launcher_foreground.png
```

Put it in `assets/images/` and set it as `adaptive_foreground_image`, as described in
[Generating the icon](#generating-the-icon).

When exporting, make sure you're keeping the **alpha/transparency**.

If GIMP shows an option related to saving transparency, don't remove it.

---

#### Step 9. What size should the logo be?

For a 512×512 foreground, start around:

##### Option A — moderately small

```text
Logo: ~350 × 350
Canvas: 512 × 512
```

##### Option B — noticeably smaller

```text
Logo: ~300 × 300
Canvas: 512 × 512
```

##### Option C — quite small

```text
Logo: ~250 × 250
Canvas: 512 × 512
```

---

## Testing GitHub workflows locally

[**`act`**](https://github.com/nektos/act) runs your `.github/workflows/` files locally inside
Docker containers, without pushing to GitHub or using Actions minutes.

### Installation

- **macOS (Homebrew)**
  ```bash
  brew install act
  ```
- **Linux**
  ```bash
  curl -s https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash
  ```
- **Windows (Chocolatey / Scoop)**
  ```bash
  choco install act
  # or
  scoop install act
  ```

### Add to path

```bash
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### Create hidden files

Create these files in the project root directory.

.secrets

```bash
# Contents of .secrets
GITHUB_TOKEN=<github-personal-access-token>
```

### Add your user to the docker group

```bash
# Add your user to the docker group
sudo usermod -aG docker $USER

# Install 'newgrp' command
sudo apt install util-linux-extra

# Apply the group changes
newgrp docker

# Verify the fix
docker ps
```

> If changes do not take effect, log out and log back in

### Common commands

> Alternatively, the `act` command can be executed as `~/bin/act`

```bash
# List all jobs in the workspace
act -l

# Run the lint job as for a pull request
act pull_request -j lint -W .github/workflows/ci.yml

# Dry run of the release workflow (shows steps without executing them)
act push --secret-file .secrets -n -W .github/workflows/release.yml

# If you get "DNS error" or "Name resolution failure", try host networking:
# act pull_request -j lint -W .github/workflows/ci.yml --network host
```

> [!NOTE]
> Given that `act` uses Docker containers to run workflows, you will need **Docker** (or an
> alternative like Podman) installed and running. A full release build also needs the Android SDK
> inside the container, so it is easier to test releases on GitHub with a throwaway tag.

---

## Stop tracking files in Git

The command, `git rm -r --cached <name-of-file-or-directory>` will remove the specified file or
folder from Git's index (the staging area) without deleting the actual files from your computer.

> The commands must be executed in the project root directory

```bash
# e.g. stop tracking build output that was committed by mistake
git rm -r --cached build/

# List every tracked file that .gitignore says to ignore
git ls-files -ci --exclude-standard

git commit -m "Stop tracking build output"
```

---

## Convert MP4 to GIF

### Install ffmpeg & gifsicle

- Linux (Ubuntu/Debian): `sudo apt update && sudo apt install ffmpeg gifsicle`
- macOS: `brew install ffmpeg gifsicle`
- Windows: Install via `winget install ffmpeg` or download from [ffmpeg.org](https://ffmpeg.org/).

```bash

ffmpeg -i input.mp4 -vf "fps=15,scale=720:-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse" output.gif

# Lossy compression
gifsicle -O3 --lossy=80 output.gif -o optimised.gif
```

### Insert GIF in README.md

```html
<p align="center">
  <img src="optimised.gif" width="600" alt="Application demo" />
</p>
```
