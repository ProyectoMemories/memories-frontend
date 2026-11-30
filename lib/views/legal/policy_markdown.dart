import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Dibuja el Markdown sencillo de la política (design.md, D84): `#` y `##`
/// como títulos, líneas con `- ` como viñetas, `**negrita**` y párrafos.
/// Lo que no reconoce se ve como texto tal cual; así no hace falta un
/// paquete de Markdown para cuatro elementos.
class PolicyMarkdown extends StatelessWidget {
  const PolicyMarkdown(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final blocks = parsePolicyMarkdown(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, block) in blocks.indexed)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : _spaceBefore(block)),
            child: _BlockView(block),
          ),
      ],
    );
  }

  static double _spaceBefore(PolicyBlock block) => switch (block.kind) {
    PolicyBlockKind.title || PolicyBlockKind.section => 20,
    PolicyBlockKind.bullet => 6,
    PolicyBlockKind.paragraph => 12,
  };
}

enum PolicyBlockKind { title, section, bullet, paragraph }

class PolicyBlock {
  const PolicyBlock(this.kind, this.text);

  final PolicyBlockKind kind;
  final String text;

  @override
  bool operator ==(Object other) =>
      other is PolicyBlock && other.kind == kind && other.text == text;

  @override
  int get hashCode => Object.hash(kind, text);

  @override
  String toString() => 'PolicyBlock(${kind.name}, $text)';
}

/// Separa el texto en bloques. Las líneas seguidas de un párrafo se unen con
/// un espacio, como en Markdown.
List<PolicyBlock> parsePolicyMarkdown(String text) {
  final blocks = <PolicyBlock>[];
  final paragraph = <String>[];
  void closeParagraph() {
    if (paragraph.isEmpty) return;
    blocks.add(PolicyBlock(PolicyBlockKind.paragraph, paragraph.join(' ')));
    paragraph.clear();
  }

  for (final rawLine in text.split('\n')) {
    final line = rawLine.trim();
    final block = switch (line) {
      _ when line.startsWith('## ') => PolicyBlock(
        PolicyBlockKind.section,
        line.substring(3).trim(),
      ),
      _ when line.startsWith('# ') => PolicyBlock(
        PolicyBlockKind.title,
        line.substring(2).trim(),
      ),
      _ when line.startsWith('- ') => PolicyBlock(
        PolicyBlockKind.bullet,
        line.substring(2).trim(),
      ),
      _ => null,
    };
    if (line.isEmpty || block != null) closeParagraph();
    if (block != null) {
      blocks.add(block);
    } else if (line.isNotEmpty) {
      paragraph.add(line);
    }
  }
  closeParagraph();
  return blocks;
}

/// Partes de una línea: `**así**` va en negrita. Un `**` sin cerrar se deja
/// como texto.
List<(String, bool)> parseBold(String text) {
  final parts = <(String, bool)>[];
  var rest = text;
  while (true) {
    final start = rest.indexOf('**');
    final end = start < 0 ? -1 : rest.indexOf('**', start + 2);
    if (end < 0) break;
    if (start > 0) parts.add((rest.substring(0, start), false));
    parts.add((rest.substring(start + 2, end), true));
    rest = rest.substring(end + 2);
  }
  if (rest.isNotEmpty) parts.add((rest, false));
  return parts;
}

class _BlockView extends StatelessWidget {
  const _BlockView(this.block);

  final PolicyBlock block;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final body = textTheme.bodyLarge?.copyWith(height: 1.5);
    return switch (block.kind) {
      PolicyBlockKind.title => Semantics(
        header: true,
        child: Text(block.text, style: textTheme.headlineSmall),
      ),
      PolicyBlockKind.section => Semantics(
        header: true,
        child: Text(block.text, style: textTheme.titleMedium),
      ),
      PolicyBlockKind.bullet => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text('•  ', style: body?.copyWith(color: AppColors.primary)),
          ),
          Expanded(child: _RichLine(block.text, style: body)),
        ],
      ),
      PolicyBlockKind.paragraph => _RichLine(block.text, style: body),
    };
  }
}

class _RichLine extends StatelessWidget {
  const _RichLine(this.text, {required this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final (part, bold) in parseBold(text))
            TextSpan(
              text: part,
              style: bold ? const TextStyle(fontWeight: FontWeight.w800) : null,
            ),
        ],
      ),
    );
  }
}
