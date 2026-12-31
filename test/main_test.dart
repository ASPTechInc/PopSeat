// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/config.dart';
import 'package:popseat/main.dart' as app;
import 'package:popseat/menu.dart';
import 'package:popseat/src/screens/home_page.dart';
import 'package:popseat/updater/update_settings.dart';

import 'helpers.dart';

void main() {
  testWidgets(
    'the application starts with the saved theme and the sample menu',
    (tester) async {
      await tester.runAsync(() => resetApp(saved: {'theme': 'dark'}));
      addTearDown(() {
        updater?.dispose();
        updater = null;
      });
      await tester.runAsync(app.main);
      await tester.pumpAndSettle();

      final home = find.byType(HomePage);
      expect(home, findsOneWidget);
      expect(Theme.of(tester.element(home)).brightness, Brightness.dark);
      expect(menu.value.products, isNotEmpty);
      // Tests run as Android, where only builds for GitHub have the updater
      expect(updater, isFdroidBuild ? isNull : isNotNull);
    },
  );
}
