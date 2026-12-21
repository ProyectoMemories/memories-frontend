import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_layout.dart';

/// Un solo diseño para teléfono y PC (CLAUDE.md §7): en pantallas anchas, el
/// contenido no pasa de [maxWidth] y queda alineado según [alignment].
class MaxWidthBox extends StatelessWidget {
  const MaxWidthBox({
    super.key,
    this.maxWidth = AppLayout.wideWidth,
    this.alignment = Alignment.center,
    this.heightFactor,
    required this.child,
  });

  final double maxWidth;
  final AlignmentGeometry alignment;

  /// 1 para medir solo lo que mide [child], aunque haya más alto (por
  /// ejemplo, en la barra de abajo del Scaffold).
  final double? heightFactor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      heightFactor: heightFactor,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Una lista que ocupa todo el ancho, con el contenido centrado en
/// [maxWidth]: [builder] recibe el margen de cada lado (lo suma a su
/// padding) y el ancho de la ventana (para decidir teléfono o PC). Así, en PC, la barra de desplazamiento queda en el borde de la
/// ventana y no pegada al contenido (pedido de Victor, 2026-12-17). En el
/// teléfono el margen es 0.
class CenteredScrollArea extends StatelessWidget {
  const CenteredScrollArea({
    super.key,
    this.maxWidth = AppLayout.wideWidth,
    required this.builder,
  });

  final double maxWidth;
  final Widget Function(BuildContext context, double side, double width)
  builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => builder(
        context,
        centeredSide(constraints.maxWidth, maxWidth),
        constraints.maxWidth,
      ),
    );
  }
}

/// El margen de cada lado que deja el contenido en [maxWidth] dentro de
/// [width]; 0 si no sobra espacio.
double centeredSide(double width, [double maxWidth = AppLayout.wideWidth]) =>
    math.max(0, (width - maxWidth) / 2);
