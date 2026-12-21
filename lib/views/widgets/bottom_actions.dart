import 'package:flutter/material.dart';

import 'max_width_box.dart';

/// Pie con el botón principal de una pantalla (y lo que vaya con él). Va
/// sobre el mismo fondo de la pantalla, sin franja ni borde propios: una
/// franja de otro color se veía suelta (pedido de Victor, 2026-12-17). Mide
/// lo mismo que el contenido (720 px en la web).
class BottomActions extends StatelessWidget {
  const BottomActions({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        // Mide solo lo que mide: también sirve de barra de abajo del
        // Scaffold, donde los avisos salen encima sin taparlo.
        child: MaxWidthBox(heightFactor: 1, child: child),
      ),
    );
  }
}
