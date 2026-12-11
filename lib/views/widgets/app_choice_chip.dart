import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Chip para elegir una opción entre varias, con el estilo del mockup
/// ("CATEGORÍA" de "Nuevo álbum"): elegido en `textPrimary`, sin elegir en
/// `iconTile`. Lo usan las categorías del álbum y los filtros de
/// Administración. [outlined] es el chip "+ Personalizada": fondo
/// transparente y borde.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.outlined = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onSelected;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.onPrimary : AppColors.chipText;
    final icon = this.icon;
    return ChoiceChip(
      label: Text(label),
      avatar: icon == null ? null : Icon(icon, size: 16, color: foreground),
      selected: selected,
      onSelected: onSelected == null ? null : (_) => onSelected!(),
      showCheckmark: false,
      // 38 px como el mockup, con el área de toque de 48 px.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: foreground,
      ),
      color: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.textPrimary
            : outlined
            ? Colors.transparent
            : AppColors.iconTile,
      ),
      side: outlined && !selected
          ? const BorderSide(color: AppColors.chipDashed, width: 1.5)
          : BorderSide.none,
      shape: const StadiumBorder(),
    );
  }
}
