// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Flutter imports:
import 'package:flutter/services.dart';

// Package imports:
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/config.dart';
import 'package:popseat/markdown.dart';
import 'package:popseat/src/shared/styles.dart';

/// Shows one of the project's own documents, which are included in the
/// application.
class DocumentPage extends StatefulWidget {
  const DocumentPage({required this.title, required this.asset, super.key});

  final String title;
  final String asset;

  @override
  State<DocumentPage> createState() => _DocumentPageState();
}

class _DocumentPageState extends State<DocumentPage> {
  late final Future<String> _text = rootBundle.loadString(widget.asset);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title, style: titleStyle)),
      body: FutureBuilder(
        future: _text,
        builder: (context, text) => ListView(
          padding: _pagePadding(context),
          children: [
            // The page already has the title
            for (final block in parseMarkdown(text.data ?? ''))
              if (block case MarkdownHeading(level: 1))
                const SizedBox.shrink()
              else
                _Block(block),
          ],
        ),
      ),
    );
  }
}

/// Shows the changelog, one card for each version.
class WhatsNewPage extends StatefulWidget {
  const WhatsNewPage({super.key});

  @override
  State<WhatsNewPage> createState() => _WhatsNewPageState();
}

class _WhatsNewPageState extends State<WhatsNewPage> {
  final Future<String> _text = rootBundle.loadString('CHANGELOG.md');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("What's new", style: titleStyle)),
      body: FutureBuilder(
        future: _text,
        builder: (context, text) => ListView(
          padding: _pagePadding(context),
          children: [
            for (final (:version, :blocks) in parseChangelog(text.data ?? ''))
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        version == appVersion
                            ? 'Version $version (installed)'
                            : 'Version $version',
                        style: h4,
                      ),
                      for (final block in blocks) _Block(block),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Keeps the end of the page above the phone's navigation bar.
EdgeInsets _pagePadding(BuildContext context) =>
    const EdgeInsets.all(16) +
    EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom);

class _Block extends StatelessWidget {
  const _Block(this.block);

  final MarkdownBlock block;

  @override
  Widget build(BuildContext context) {
    final words = Text.rich(
      TextSpan(
        children: [
          for (final (:text, :isBold) in parseInline(block.text))
            TextSpan(
              text: text,
              style: isBold
                  ? const TextStyle(fontWeight: FontWeight.w700)
                  : null,
            ),
        ],
      ),
      style: block is MarkdownHeading ? h6 : null,
    );
    return Padding(
      padding: EdgeInsets.only(top: block is MarkdownHeading ? 20 : 8),
      child: switch (block) {
        MarkdownHeading() => Semantics(header: true, child: words),
        MarkdownItem() => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ExcludeSemantics(child: Text('•  ')),
            Expanded(child: words),
          ],
        ),
        MarkdownParagraph() => words,
      },
    );
  }
}
