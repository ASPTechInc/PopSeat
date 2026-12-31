// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:io';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:popseat/config.dart';
import 'package:popseat/markdown.dart';

void main() {
  test('joins wrapped lines and separates lists and headings', () {
    final blocks = parseMarkdown(
      '# Title\n\nOne\ntwo\n\n- a\n  b\n- c\n---\nd',
    );
    expect(blocks.map((block) => (block.runtimeType, block.text)), [
      (MarkdownHeading, 'Title'),
      (MarkdownParagraph, 'One two'),
      (MarkdownItem, 'a b'),
      (MarkdownItem, 'c'),
      (MarkdownParagraph, 'd'),
    ]);
  });

  test('turns table rows into list items without the heading row', () {
    final blocks = parseMarkdown(
      'Before\n| Name | Use | Kept |\n| --- | --- | --- |\n'
      '| Seat | Delivery | 24 h |\n| Cart | Order | No |\nAfter',
    );
    expect(blocks.map((block) => block.text), [
      'Before',
      '**Seat**: Delivery; 24 h',
      '**Cart**: Order; No',
      'After',
    ]);
    expect(blocks.whereType<MarkdownItem>(), hasLength(2));
  });

  test('keeps bold text and only the words of links and code', () {
    expect(parseInline('**Cart** - see [the `docs`](https://x.org)'), [
      (text: 'Cart', isBold: true),
      (text: ' - see the docs', isBold: false),
    ]);
  });

  test('splits a changelog into versions', () {
    final entries = parseChangelog(
      '# [v1.1.0](link)\n\nNew\n\n# [v1.0.0](link)\n\n## Fixes\n\n- One',
    );
    expect(entries.map((entry) => entry.version), ['1.1.0', '1.0.0']);
    expect(entries.last.blocks.map((block) => block.text), ['Fixes', 'One']);
  });

  test('the changelog starts with the version of the application', () {
    final changelog = File('CHANGELOG.md').readAsStringSync();
    expect(parseChangelog(changelog).first.version, appVersion);
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('\nversion: $appVersion+'));
  });
}
