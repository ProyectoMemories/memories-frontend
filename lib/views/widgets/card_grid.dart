import 'package:flutter/material.dart';

/// Cuadrícula de tarjetas polaroid (álbumes en Inicio, recuerdos del álbum):
/// filas de [columns] con la altura de su tarjeta más alta, no celdas fijas.
class CardGrid extends StatelessWidget {
  const CardGrid({
    super.key,
    required this.itemCount,
    required this.columns,
    required this.itemBuilder,
    this.rowGap = 16,
  });

  final int itemCount;
  final int columns;
  final IndexedWidgetBuilder itemBuilder;

  /// 16 px en Inicio y 18 px en Recuerdos, como el mockup.
  final double rowGap;

  /// Desde este ancho (PC) van 3 columnas en vez de 2 (W4Inicio).
  static const wideFrom = 600.0;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < itemCount; start += columns) {
      if (rows.isNotEmpty) rows.add(SizedBox(height: rowGap));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = start; i < start + columns; i++) ...[
              if (i > start) const SizedBox(width: 14),
              Expanded(
                child: i < itemCount
                    ? itemBuilder(context, i)
                    : const SizedBox(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}
