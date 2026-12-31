// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/services.dart';

// Package imports:
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/main.dart';
import 'package:popseat/menu.dart';
import 'package:popseat/order_server.dart';
import 'package:popseat/router.dart';
import 'package:popseat/settings.dart';
import 'package:popseat/src/shared/message.dart';
import 'package:popseat/src/shared/product_card.dart';
import 'package:popseat/src/shared/styles.dart';

/// The concessions menu, split into tabs.
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  MenuTab _tab = MenuTab.combos;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshMenu());
  }

  /// Gets the cinema's own menu. Without one, the current menu stays.
  Future<void> _refreshMenu() async {
    if (settings.server.isEmpty) return;
    final latest = await OrderServer(settings.server).fetchMenu();
    if (latest != null) menu.value = latest;
  }

  Future<void> _openShowtimes() async {
    final website = menu.value.website;
    var opened = false;
    try {
      opened =
          website != null &&
          await launchUrl(website, mode: LaunchMode.inAppBrowserView);
    } on PlatformException catch (error) {
      debugPrint('Website not opened: $error'); // No browser on the phone
    }
    if (!opened && mounted) {
      showMessage(context, 'Could not open the showtimes page.');
    }
  }

  Future<void> _onTabTapped(int index) async {
    // Showtime comes after the menu tabs. It opens a website, so the
    // selected tab stays as it was.
    if (index == MenuTab.values.length) return _openShowtimes();
    setState(() => _tab = MenuTab.values[index]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Seat $seatNumber', style: titleStyle),
        actions: <Widget>[
          IconButton(
            tooltip: 'Search',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
            icon: const Icon(Icons.search),
          ),
          const CartButton(),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: menu,
        builder: (context, menu, child) => ListView(
          // Remembers how far each tab was scrolled
          key: PageStorageKey(_tab),
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            for (final section in menu.inTab(_tab))
              if (_tab == MenuTab.combos) _Row(section) else _Grid(section),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab.index,
        onDestinationSelected: _onTabTapped,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.fastfood), label: 'Combos'),
          NavigationDestination(icon: Icon(Icons.cake), label: 'Sweets'),
          NavigationDestination(icon: Icon(Icons.local_drink), label: 'Drinks'),
          NavigationDestination(
            icon: Icon(Icons.local_movies),
            label: 'Showtime',
          ),
        ],
      ),
    );
  }
}

/// Opens the cart and shows how many items are in it.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, child) => IconButton(
        tooltip: 'Cart',
        onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
        icon: Semantics(
          // Without this, screen readers only say the number
          label: 'Cart, ${cart.count} ${cart.count == 1 ? 'item' : 'items'}',
          excludeSemantics: true,
          child: Badge.count(
            count: cart.count,
            isLabelVisible: !cart.isEmpty,
            child: const Icon(Icons.shopping_cart),
          ),
        ),
      ),
    );
  }
}

/// A section's products side by side, scrolling sideways.
class _Row extends StatelessWidget {
  const _Row(this.section);

  final MenuSection section;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(section.title, style: h4),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          // Makes every card as tall as the one with the longest name
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final product in section.products) ProductCard(product),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A section's products in a grid.
class _Grid extends StatelessWidget {
  const _Grid(this.section);

  final MenuSection section;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [for (final product in section.products) ProductCard(product)],
    );
  }
}
