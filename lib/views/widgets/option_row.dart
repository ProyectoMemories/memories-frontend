import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Título de una fila (15 px, 800, igual en todas) y su subtítulo opcional
/// (12 px, 700, `textSecondary`), medidos del mockup.
class _RowText extends StatelessWidget {
  const _RowText({
    required this.label,
    required this.subtitle,
    required this.color,
  });

  final String label;
  final String? subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 1),
            Text(
              subtitle,
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Fila con ícono, título, subtítulo opcional y flecha (58 px de alto en el
/// mockup): las tarjetas de Perfil y "Opciones del álbum". Con [selected] es
/// una opción entre varias ("Ordenar fotos"): ✓ en la elegida, sin flecha.
class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.isLoading = false,
    this.loadingLabel,
    this.isDanger = false,
    this.selected,
  });

  final IconData icon;
  final String label;

  /// Línea chica bajo el título ("Vuelve cuando quieras"), como en el mockup.
  final String? subtitle;

  /// null: desactivada (por ejemplo, mientras otra fila espera).
  final VoidCallback? onTap;
  final bool isLoading;

  /// Para el lector de pantalla mientras [isLoading] ("Cerrando sesión").
  final String? loadingLabel;

  /// Ícono y título en rojo ("Eliminar cuenta"); el subtítulo no cambia.
  final bool isDanger;

  /// null: fila que lleva a otra parte (con flecha).
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final color = isDanger ? AppColors.danger : AppColors.textPrimary;
    final selected = this.selected;
    final row = InkWell(
      onTap: isLoading ? null : onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 14),
              Expanded(
                child: _RowText(label: label, subtitle: subtitle, color: color),
              ),
              if (isLoading)
                SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: loadingLabel,
                  ),
                )
              else if (selected == null)
                const Icon(Icons.chevron_right, color: AppColors.textSecondary)
              else
                // El mismo ancho con y sin ✓: los títulos no se mueven.
                SizedBox.square(
                  dimension: 24,
                  child: selected
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
    if (selected == null) return row;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: row,
    );
  }
}
