import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Renders docs/GUIDELINES.md (bundled as an asset) with Contrast type.
/// A minimal Markdown subset: headings, bullets, quotes, code fences,
/// paragraphs, **bold** and `code` spans.
class GuidelinesPage extends StatefulWidget {
  const GuidelinesPage({super.key});

  @override
  State<GuidelinesPage> createState() => _GuidelinesPageState();
}

class _GuidelinesPageState extends State<GuidelinesPage> {
  late final Future<String> _doc = rootBundle.loadString(
    'assets/GUIDELINES.md',
  );
  String _query = '';

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: _doc,
    builder: (context, snap) {
      if (snap.hasError) {
        return const ContrastEmptyState(
          kind: ContrastEmptyKind.error,
          title: 'Could not load the guidelines',
          message: 'Run example/tool/sync_guidelines.sh and rebuild.',
        );
      }
      if (!snap.hasData) {
        return const Center(child: ContrastSpinner());
      }
      final blocks = _filter(_parse(snap.data!), _query);
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          ContrastSpace.lg,
          ContrastSpace.lg,
          ContrastSpace.lg,
          ContrastSpace.xxxl,
        ),
        itemCount: blocks.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: ContrastSpace.lg),
              child: ContrastSearchField(
                hint: 'Filter guidelines',
                onChanged: (v) => setState(() => _query = v),
              ),
            );
          }
          // The document is written in English, so its blocks keep LTR
          // even when the gallery chrome is mirrored: text direction
          // follows the content language, not the UI direction.
          return Directionality(
            // contrast-ignore: hard-coded-direction — English guideline text.
            textDirection: TextDirection.ltr,
            child: _BlockView(blocks[i - 1]),
          );
        },
      );
    },
  );
}

enum _Kind { h1, h2, h3, bullet, quote, code, paragraph }

class _Block {
  _Block(this.kind, this.text, {this.section = ''});

  final _Kind kind;
  final String text;
  final String section;
}

List<_Block> _parse(String md) {
  final out = <_Block>[];
  final lines = md.split('\n');
  var section = '';
  var inCode = false;
  final code = StringBuffer();
  final para = StringBuffer();

  void flushPara() {
    if (para.isNotEmpty) {
      out.add(
        _Block(_Kind.paragraph, para.toString().trim(), section: section),
      );
      para.clear();
    }
  }

  for (final raw in lines) {
    final line = raw.trimRight();
    if (line.startsWith('```')) {
      if (inCode) {
        out.add(
          _Block(_Kind.code, code.toString().trimRight(), section: section),
        );
        code.clear();
      } else {
        flushPara();
      }
      inCode = !inCode;
      continue;
    }
    if (inCode) {
      code.writeln(raw);
      continue;
    }
    if (line.isEmpty) {
      flushPara();
    } else if (line.startsWith('### ')) {
      flushPara();
      out.add(_Block(_Kind.h3, line.substring(4), section: section));
    } else if (line.startsWith('## ')) {
      flushPara();
      section = line.substring(3);
      out.add(_Block(_Kind.h2, section, section: section));
    } else if (line.startsWith('# ')) {
      flushPara();
      out.add(_Block(_Kind.h1, line.substring(2)));
    } else if (line.startsWith('- ') || line.startsWith('* ')) {
      flushPara();
      out.add(_Block(_Kind.bullet, line.substring(2), section: section));
    } else if (RegExp(r'^\d+\. ').hasMatch(line)) {
      flushPara();
      out.add(_Block(_Kind.bullet, line, section: section));
    } else if (line.startsWith('> ')) {
      flushPara();
      out.add(_Block(_Kind.quote, line.substring(2), section: section));
    } else if (line.startsWith('|') || line.startsWith('---')) {
      continue;
    } else {
      para.write('$line ');
    }
  }
  flushPara();
  return out;
}

List<_Block> _filter(List<_Block> blocks, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return blocks;
  final sections = blocks
      .where((b) => b.text.toLowerCase().contains(q))
      .map((b) => b.section)
      .toSet();
  return blocks
      .where((b) => b.kind != _Kind.h1 && sections.contains(b.section))
      .toList();
}

class _BlockView extends StatelessWidget {
  const _BlockView(this.block);

  final _Block block;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final c = context.colors;
    Widget rich(TextStyle style) => Text.rich(_spans(block.text, style, c));
    switch (block.kind) {
      case _Kind.h1:
        return Padding(
          padding: const EdgeInsets.only(bottom: ContrastSpace.md),
          child: Semantics(
            header: true,
            child: Text(block.text, style: t.headlineMedium),
          ),
        );
      case _Kind.h2:
        return Padding(
          padding: const EdgeInsets.only(
            top: ContrastSpace.xxl,
            bottom: ContrastSpace.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ContrastDivider(),
              ContrastSpace.gapMd,
              Semantics(
                header: true,
                child: Text(block.text, style: t.headlineSmall),
              ),
            ],
          ),
        );
      case _Kind.h3:
        return Padding(
          padding: const EdgeInsets.only(
            top: ContrastSpace.lg,
            bottom: ContrastSpace.xs,
          ),
          child: Semantics(
            header: true,
            child: Text(block.text, style: t.titleMedium),
          ),
        );
      case _Kind.bullet:
        final isDo = block.text.startsWith('**Do**');
        final isDont =
            block.text.startsWith('**Don’t**') ||
            block.text.startsWith("**Don't**");
        return Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ContrastSpace.xs,
            bottom: ContrastSpace.xs,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: ContrastSpace.xl,
                child: Padding(
                  padding: const EdgeInsets.only(top: ContrastSpace.xxs),
                  child: isDo
                      ? const ContrastIcon(
                          ContrastIcons.check,
                          size: ContrastSize.iconXs,
                        )
                      : isDont
                      ? const ContrastIcon(
                          ContrastIcons.close,
                          size: ContrastSize.iconXs,
                        )
                      : Text('•', style: t.bodyMedium),
                ),
              ),
              Expanded(child: rich(t.bodyMedium)),
            ],
          ),
        );
      case _Kind.quote:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: ContrastSpace.sm),
          padding: const EdgeInsetsDirectional.only(start: ContrastSpace.md),
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(
                color: c.textPrimary,
                width: ContrastStroke.bar,
              ),
            ),
          ),
          child: rich(t.bodyMedium.copyWith(fontWeight: ContrastWeight.medium)),
        );
      case _Kind.code:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: ContrastSpace.sm),
          padding: const EdgeInsets.all(ContrastSpace.md),
          decoration: BoxDecoration(
            color: c.surfaceSunken,
            borderRadius: ContrastRadius.mdAll,
            border: Border.all(color: c.borderSubtle),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Directionality(
              // contrast-ignore: hard-coded-direction — code reads LTR.
              textDirection: TextDirection.ltr,
              child: Text(
                block.text,
                style: t.bodySmall.copyWith(fontFamily: 'monospace'),
              ),
            ),
          ),
        );
      case _Kind.paragraph:
        return Padding(
          padding: const EdgeInsets.only(bottom: ContrastSpace.sm),
          child: rich(t.bodyMedium.copyWith(color: c.textPrimary)),
        );
    }
  }
}

TextSpan _spans(String text, TextStyle base, ContrastColors c) {
  final children = <InlineSpan>[];
  final re = RegExp(r'(\*\*[^*]+\*\*|`[^`]+`)');
  var last = 0;
  for (final m in re.allMatches(text)) {
    if (m.start > last) {
      children.add(TextSpan(text: text.substring(last, m.start)));
    }
    final s = m.group(0)!;
    if (s.startsWith('**')) {
      children.add(
        TextSpan(
          text: s.substring(2, s.length - 2),
          style: const TextStyle(fontWeight: ContrastWeight.bold),
        ),
      );
    } else {
      children.add(
        TextSpan(
          text: s.substring(1, s.length - 1),
          style: TextStyle(
            fontFamily: 'monospace',
            backgroundColor: c.surfaceSelected,
          ),
        ),
      );
    }
    last = m.end;
  }
  if (last < text.length) children.add(TextSpan(text: text.substring(last)));
  return TextSpan(style: base, children: children);
}
