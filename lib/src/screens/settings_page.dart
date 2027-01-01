// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/services.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:popseat/backup.dart';
import 'package:popseat/cart.dart';
import 'package:popseat/config.dart';
import 'package:popseat/menu.dart';
import 'package:popseat/order_server.dart';
import 'package:popseat/settings.dart';
import 'package:popseat/src/screens/documents.dart';
import 'package:popseat/src/shared/message.dart';
import 'package:popseat/src/shared/styles.dart';
import 'package:popseat/updater/update_settings.dart';

/// The order server, theme, updates, backups and information about the
/// application.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _server = TextEditingController(
    text: settings.server,
  );
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _server.dispose();
    super.dispose();
  }

  /// Saves the address only if a server with a menu answers there.
  Future<void> _saveServer() async {
    final address = Settings.cleanAddress(_server.text);
    if (address == null) {
      setState(() => _error = 'Enter an address that starts with https://');
      return;
    }
    setState(() {
      _error = null;
      _checking = true;
    });
    if (address.isEmpty) {
      await loadSampleMenu();
    } else {
      final latest = await OrderServer(address).fetchMenu();
      if (latest == null) {
        if (!mounted) return;
        setState(() {
          _checking = false;
          _error = 'No PopSeat order server answered there.';
        });
        return;
      }
      menu.value = latest;
    }
    // Another cinema may not sell what is in the cart
    if (address != settings.server) cart.clear();
    await settings.setServer(address);
    if (!mounted) return;
    _server.text = address;
    setState(() => _checking = false);
    showMessage(
      context,
      address.isEmpty ? 'Order server removed.' : 'Order server saved.',
    );
  }

  /// Opens a link in the browser or copies it if there is no browser.
  Future<void> _open(String link) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException catch (error) {
      debugPrint('Link not opened: $error');
    }
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: link));
    if (mounted) showMessage(context, 'No browser found. Link copied.');
  }

  Future<void> _show(Widget page) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (context) => page),
  );

  Future<void> _saveBackup() async {
    String message;
    try {
      final saved = await FilePicker.saveFile(
        fileName: Backup.fileName(DateTime.now()),
        bytes: Backup.create(),
      );
      if (saved == null) return; // Cancelled
      message = 'Backup saved.';
    } on Exception catch (error) {
      debugPrint('Backup failed: $error');
      message = 'The backup could not be saved.';
    }
    if (mounted) showMessage(context, message);
  }

  Future<void> _restoreBackup() async {
    String message;
    try {
      // Phones cannot filter by an ending they do not know, such as .backup,
      // so any file can be chosen and its contents are checked
      final file = await FilePicker.pickFile();
      if (file == null || !mounted || !await _confirmRestore()) return;
      if ((await file.length() ?? 0) > Backup.maxBytes) {
        throw const InvalidBackup();
      }
      await Backup.restore(await file.readAsBytes());
      _server.text = settings.server;
      message = 'Backup restored.';
      await _loadMenu();
    } on InvalidBackup {
      message = 'This is not a PopSeat backup or it is damaged.';
    } on NewerBackup {
      message = 'This backup needs a newer version of PopSeat.';
    } on Exception catch (error) {
      debugPrint('Restore failed: $error');
      message = 'The backup could not be read.';
    }
    if (mounted) showMessage(context, message);
  }

  /// Shows the menu that belongs to the restored server, if it answers.
  Future<void> _loadMenu() async {
    await loadSampleMenu();
    // The sample stays if the server is off or does not answer
    if (settings.server.isEmpty) return;
    final latest = await OrderServer(settings.server).fetchMenu();
    if (latest != null) menu.value = latest;
  }

  Future<bool> _confirmRestore() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore this backup?'),
        content: const Text('It replaces your settings and your cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings', style: titleStyle)),
      body: ListView(
        // Keeps the last item above the phone's navigation bar
        padding:
            const EdgeInsets.all(16) +
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          const Text('Order server', style: h4),
          const SizedBox(height: 8),
          TextField(
            controller: _server,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onSubmitted: (_) => _checking ? null : _saveServer(),
            decoration: InputDecoration(
              hintText: 'https://orders.example.com',
              helperText:
                  'Enter the web address of a cinema. Leave empty '
                  'to use the default sample address.',
              helperMaxLines: 2,
              errorText: _error,
              errorMaxLines: 2,
              border: const OutlineInputBorder(),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: _checking ? null : _saveServer,
              child: Text(_checking ? 'Checking…' : 'Save'),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Theme', style: h4),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: settings,
            builder: (context, child) => SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (mode) => settings.setThemeMode(mode.single),
            ),
          ),
          if (!isFdroidBuild)
            if (updater case final updater?) UpdateSettings(updater),
          const SizedBox(height: 24),
          const Text('Backup', style: h4),
          _tile(
            Icons.save_alt,
            'Create a backup',
            'Save the application\'s settings and cart',
            _saveBackup,
          ),
          _tile(
            Icons.settings_backup_restore,
            'Restore a backup',
            'Replaces your current settings and cart',
            _restoreBackup,
          ),
          const SizedBox(height: 24),
          const Text('About', style: h4),
          _tile(
            Icons.new_releases_outlined,
            "What's new",
            'Version: $appVersion',
            () => _show(const WhatsNewPage()),
          ),
          _tile(
            Icons.privacy_tip_outlined,
            'Privacy policy',
            null,
            () => _show(
              const DocumentPage(
                title: 'Privacy policy',
                asset: 'PRIVACY_POLICY.md',
              ),
            ),
          ),
          _tile(
            Icons.balance,
            'Licence',
            null,
            () => _show(const DocumentPage(title: 'Licence', asset: 'LICENSE')),
          ),
          _tile(
            Icons.description_outlined,
            'Open source licences',
            'Licences of packages, fonts and drawings '
                'used in the application',
            () => showLicensePage(
              context: context,
              applicationName: appName,
              applicationVersion: appVersion,
            ),
          ),
          _tile(
            Icons.code,
            'Source code',
            null,
            () => _open(repository),
            external: true,
          ),
          _tile(
            Icons.bug_report_outlined,
            'Report a problem',
            null,
            () => _open('$repository/issues'),
            external: true,
          ),
        ],
      ),
    );
  }

  Widget _tile(
    IconData icon,
    String title,
    String? subtitle,
    VoidCallback onTap, {
    bool external = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: external ? const Icon(Icons.open_in_new, size: 20) : null,
      onTap: onTap,
    );
  }
}
