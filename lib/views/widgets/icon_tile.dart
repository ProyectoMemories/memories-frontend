import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Cuadro del ícono de los avisos (correo, candado). Es decoración.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.size = 80});

  final IconData icon;

  /// 80 px en los avisos; 64 px en Recupera tu contraseña.
  final double size;

  @override
  Widget build(BuildContext context) {
    // Mismas proporciones que el cuadro de 80 px del mockup.
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.iconTile,
          borderRadius: BorderRadius.circular(size * 22 / 80),
        ),
        child: Icon(icon, size: size * 38 / 80, color: AppColors.primary),
      ),
    );
  }
}
