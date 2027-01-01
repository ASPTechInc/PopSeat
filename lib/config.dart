// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT
import 'package:material_ui/material_ui.dart';

const String appName = 'PopSeat';

/// Keep in step with `version` in pubspec.yaml (a test checks this).
const String appVersion = '1.0.0';

const String repository = 'https://github.com/ASPTechInc/PopSeat';

/// Set with `--dart-define=FDROID_BUILD=true`. F-Droid and other application
/// stores deliver updates themselves, so the updater is left out of the
/// application.
const bool isFdroidBuild = bool.fromEnvironment('FDROID_BUILD');

/// The British English locale used throughout the application.
const Locale locale = Locale('en', 'GB');
