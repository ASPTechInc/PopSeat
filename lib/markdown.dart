// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

/// Reads the small part of Markdown that the project's own documents use:
/// headings, paragraphs, lists, tables, bold text, code and links.
library;

sealed class MarkdownBlock {
  const MarkdownBlock(this.text);

  final String text;
}

class MarkdownHeading extends MarkdownBlock {
  const MarkdownHeading(this.level, super.text);

  final int level;
}

class MarkdownParagraph extends MarkdownBlock {
  const MarkdownParagraph(super.text);
}

/// An item of a list or a row of a table.
class MarkdownItem extends MarkdownBlock {
  const MarkdownItem(super.text);
}

List<MarkdownBlock> parseMarkdown(String source) {
  final blocks = <MarkdownBlock>[];
  // Lines that belong together are joined, as they are wrapped in the file.
  final lines = <String>[];
  var isItem = false;
  void finish() {
    if (lines.isEmpty) return;
    final text = lines.join(' ');
    blocks.add(isItem ? MarkdownItem(text) : MarkdownParagraph(text));
    lines.clear();
    isItem = false;
  }

  var tableRow = 0;
  for (final line in source.split('\n').map((line) => line.trim())) {
    if (line.startsWith('|')) {
      finish();
      // The first two rows are the headings and the line below them.
      if (++tableRow > 2) {
        final cells = line.substring(1, line.length - 1).split('|');
        blocks.add(
          MarkdownItem(
            '**${cells.first.trim()}**: '
            '${cells.skip(1).map((cell) => cell.trim()).join('; ')}',
          ),
        );
      }
      continue;
    }
    tableRow = 0;
    final heading = RegExp(r'^(#{1,6}) (.+)$').firstMatch(line);
    if (line.isEmpty || RegExp(r'^-{3,}$').hasMatch(line)) {
      finish();
    } else if (heading != null) {
      finish();
      blocks.add(MarkdownHeading(heading[1]!.length, heading[2]!));
    } else if (line.startsWith('- ')) {
      finish();
      isItem = true;
      lines.add(line.substring(2));
    } else {
      lines.add(line);
    }
  }
  finish();
  return blocks;
}

/// Splits [text] into parts that are bold or not, without the other marks.
/// Only the words of a link are kept.
///
/// Splitting at `**` makes every second part bold: `a **b** c` is a, b, c.
List<({String text, bool isBold})> parseInline(String text) {
  final plain = text
      .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]+\)'), (link) => link[1]!)
      .replaceAll('`', '');
  return [
    for (final (index, part) in plain.split('**').indexed)
      if (part.isNotEmpty) (text: part, isBold: index.isOdd),
  ];
}

/// One version in the changelog.
typedef ChangelogEntry = ({String version, List<MarkdownBlock> blocks});

/// Splits the changelog into versions, newest first. Each starts with a
/// heading such as `# [v1.0.0](link)`.
List<ChangelogEntry> parseChangelog(String source) {
  final entries = <ChangelogEntry>[];
  for (final block in parseMarkdown(source)) {
    if (block case MarkdownHeading(level: 1)) {
      final version = RegExp(r'\d+\.\d+\.\d+').firstMatch(block.text)?[0];
      if (version != null) entries.add((version: version, blocks: []));
    } else if (entries.isNotEmpty) {
      entries.last.blocks.add(block);
    }
  }
  return entries;
}
