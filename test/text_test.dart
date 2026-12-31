// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:io';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

void main() {
  final files = [
    for (final folder in ['lib', 'docs', 'fastlane', 'server', '.github'])
      ...Directory(folder).listSync(recursive: true).whereType<File>(),
    ...Directory.current.listSync().whereType<File>(),
  ].where((file) => RegExp(r'\.(dart|md|txt|json|ya?ml)$').hasMatch(file.path));

  test('there are no emojis in the application or its documents', () {
    final emoji = RegExp(
      r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}]',
      unicode: true,
    );
    for (final file in files) {
      expect(emoji.hasMatch(file.readAsStringSync()), isFalse, reason: '$file');
    }
  });

  test('every version code of the release has store notes', () {
    final version = RegExp(
      r'^version: .+\+(\d+)$',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())![1]!;
    for (final abi in [1, 2, 3]) {
      final notes = File(
        'fastlane/metadata/android/en-GB/changelogs/$version$abi.txt',
      );
      expect(notes.existsSync(), isTrue, reason: notes.path);
      expect(notes.readAsStringSync().length, lessThanOrEqualTo(500));
    }
  });
}
