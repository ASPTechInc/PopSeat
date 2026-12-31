// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:async';

// Package imports:
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/src/shared/styles.dart';
import 'package:popseat/updater/updater.dart';

/// Set in `main()`, except in F-Droid builds.
Updater? updater;

/// The part of the settings about updates. Not in F-Droid builds.
class UpdateSettings extends StatelessWidget {
  const UpdateSettings(this.updater, {super.key});

  final Updater updater;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: updater,
      builder: (context, child) {
        final version = updater.version ?? '';
        final isReady = updater.status == UpdateStatus.ready;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            const Text('Updates', style: h4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.update),
              title: const Text('Update automatically'),
              subtitle: const Text(
                'Checks GitHub once a day and installs new versions when you '
                'leave the application',
              ),
              value: updater.isAutomatic,
              onChanged: (value) => updater.isAutomatic = value,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(isReady ? Icons.install_mobile : Icons.refresh),
              title: Text(isReady ? 'Install the update' : 'Check for updates'),
              subtitle: Text(switch (updater.status) {
                UpdateStatus.idle => 'Looks on GitHub now',
                UpdateStatus.checking => 'Checking…',
                UpdateStatus.upToDate => 'You have the newest version.',
                UpdateStatus.downloading =>
                  'Downloading version $version: '
                      '${(updater.progress * 100).round()}%',
                UpdateStatus.ready => 'Version $version is ready.',
                UpdateStatus.failed => 'The update did not work. Try again.',
              }),
              enabled: !updater.isBusy,
              onTap: () => unawaited(
                isReady ? updater.installPrepared() : updater.update(),
              ),
            ),
          ],
        );
      },
    );
  }
}
