import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// El marco tipo polaroid de las tarjetas (álbum en Inicio, recuerdo en el
/// álbum): girado según su lugar en la cuadrícula, con sombra, tocable, y
/// leído como un solo botón con [label].
class PolaroidFrame extends StatelessWidget {
  const PolaroidFrame({
    super.key,
    required this.index,
    required this.label,
    required this.onTap,
    required this.child,
  });

  /// Posición en la cuadrícula: decide el giro, como en el mockup.
  final int index;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  static const _degrees = [-2.0, 1.5, 1.0, -1.5];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Transform.rotate(
        angle: _degrees[index % _degrees.length] * math.pi / 180,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(4),
          shadowColor: AppColors.polaroidShadow,
          elevation: 3,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
