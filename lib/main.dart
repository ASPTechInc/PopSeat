// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:popseat/config.dart';
import 'package:popseat/menu.dart';
import 'package:popseat/router.dart';
import 'package:popseat/settings.dart';
import 'package:popseat/src/screens/cart.dart';
import 'package:popseat/src/screens/dashboard.dart';
import 'package:popseat/src/screens/home_page.dart';
import 'package:popseat/src/screens/search.dart';
import 'package:popseat/src/screens/settings_page.dart';
import 'package:popseat/src/shared/colors.dart';
import 'package:popseat/updater/update_settings.dart';
import 'package:popseat/updater/updater.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(bundledLicences);
  await Future.wait([settings.load(), loadSampleMenu()]);
  if (!isFdroidBuild && defaultTargetPlatform == TargetPlatform.android) {
    updater = Updater(await SharedPreferences.getInstance());
  }
  runApp(const MyApp());
}

/// The seat the order is delivered to, entered on the home page.
String seatNumber = '';

/// The licences of the application itself and of the fonts and drawings it
/// includes. Flutter adds the licences of the packages.
Stream<LicenseEntry> bundledLicences() async* {
  const files = {
    'PopSeat': 'LICENSE',
    'Noto Emoji (drawings)': 'LICENSES/Apache-2.0.txt',
    'Poppins and Pacifico (fonts)': 'LICENSES/OFL-1.1.txt',
  };
  for (final MapEntry(key: name, value: file) in files.entries) {
    yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(file));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, child) => MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        // British wording in Flutter's own pages, such as the licence list
        locale: const Locale('en', 'GB'),
        supportedLocales: const [Locale('en', 'GB')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: appTheme(Brightness.light),
        darkTheme: appTheme(Brightness.dark),
        themeMode: settings.themeMode,
        home: const HomePage(),
        routes: <String, WidgetBuilder>{
          AppRoutes.dashboard: (context) => const Dashboard(),
          AppRoutes.cart: (context) => const CartPage(),
          AppRoutes.search: (context) => const SearchPage(),
          AppRoutes.settings: (context) => const SettingsPage(),
        },
      ),
    );
  }
}
