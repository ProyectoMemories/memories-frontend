import 'package:flutter/material.dart';

/// Qué pasa, en puntos, con el estilo de las hojas (desactivar, eliminar y
/// Administración). Un tramo en negrita marca lo importante.
class SheetPoints extends StatelessWidget {
  const SheetPoints(this.points, {super.key});

  final List<TextSpan> points;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: Theme.of(context).textTheme.bodyMedium,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          for (final point in points)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ExcludeSemantics(child: Text('•  ')),
                Expanded(child: Text.rich(point)),
              ],
            ),
        ],
      ),
    );
  }
}
