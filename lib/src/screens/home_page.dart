// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/config.dart';
import 'package:popseat/main.dart';
import 'package:popseat/router.dart';
import 'package:popseat/src/shared/message.dart';
import 'package:popseat/src/shared/styles.dart';

/// The first screen: asks for the seat number before showing the menu.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final seat = _controller.text.trim();
    if (seat.length < 2) {
      showMessage(context, 'Enter the seat number shown on your seat.');
      return;
    }
    seatNumber = seat;
    // Replaces this page, so Back leaves the application instead of returning
    // here
    await Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            'assets/images/background.webp',
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          // Centred when it fits and scrolls when the keyboard covers it
          Center(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(28),
              children: <Widget>[
                const Text(
                  appName,
                  style: logoStyle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.go,
                  onSubmitted: (_) => _continue(),
                  decoration: InputDecoration(
                    labelText: 'Seat number',
                    prefixIcon: const Icon(Icons.event_seat),
                    filled: true,
                    fillColor: colors.surface,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _continue,
                  child: const Text('Continue'),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.settings),
                  icon: const Icon(Icons.settings),
                  label: const Text('Settings'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
