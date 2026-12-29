import 'package:flutter/material.dart';

import '../../repositories/descriptions_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'text_author.dart';

/// Tarjeta de un texto suelto (HU-41, V4TextoGuardado, design.md §18.1):
/// el ícono, el texto entre comillas y quién lo escribió. Hasta 6 líneas y
/// "Ver todo" (P6). Con [onTap] (puede corregirlo o borrarlo) es un botón
/// y lleva el ícono de opciones.
class TextCard extends StatefulWidget {
  const TextCard({super.key, required this.text, required this.me, this.onTap});

  final Description text;

  /// Mi @usuario, para "Escrito por ti".
  final String? me;
  final VoidCallback? onTap;

  static const collapsedLines = 6;

  @override
  State<TextCard> createState() => _TextCardState();
}

class _TextCardState extends State<TextCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final author = textAuthorAndDate(widget.text, widget.me);
    final onTap = widget.onTap;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: Icon(Icons.notes, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _QuoteText(
                  text: quoted(widget.text.text),
                  expanded: _expanded,
                  onToggle: () => setState(() => _expanded = !_expanded),
                ),
                const SizedBox(height: 3),
                Text(author, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
          // Sin el ícono no se notaba que la tarjeta se toca (prueba manual
          // de M1). Es solo una señal: el botón es toda la tarjeta.
          if (onTap != null) ...[
            const SizedBox(width: 6),
            const ExcludeSemantics(
              child: Icon(
                Icons.more_horiz,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
    // Como la tarjeta del lector: fondo claro y radio 16, sin sombra.
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : Semantics(
              button: true,
              hint: 'Opciones',
              child: InkWell(onTap: onTap, child: content),
            ),
    );
  }
}

/// El texto, cortado a [TextCard.collapsedLines] si no está abierto, con
/// "Ver todo" / "Ver menos" solo cuando no cabe.
class _QuoteText extends StatelessWidget {
  const _QuoteText({
    required this.text,
    required this.expanded,
    required this.onToggle,
  });

  final String text;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final style = quoteStyle(15);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: TextCard.collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: style,
              maxLines: expanded ? null : TextCard.collapsedLines,
              overflow: expanded ? null : TextOverflow.ellipsis,
            ),
            if (overflows)
              TextButton(
                onPressed: onToggle,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(expanded ? 'Ver menos' : 'Ver todo'),
              ),
          ],
        );
      },
    );
  }
}
