import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Selector de partes del mockup (".seg": "Un día · Rango", "Álbumes ·
/// Recuerdos"): fondo `iconTile` y la parte elegida en `surface`.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.subtitleOf,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;

  /// Segunda línea de cada parte ("Sube y genera" bajo "Editor").
  final String Function(T value)? subtitleOf;

  /// null mientras algo se envía.
  final ValueChanged<T>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.iconTile,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        spacing: 4,
        children: [
          for (final value in values)
            Expanded(child: _part(context, value, value == selected)),
        ],
      ),
    );
  }

  Widget _part(BuildContext context, T value, bool isSelected) {
    final onSelected = this.onSelected;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        elevation: isSelected ? 1 : 0,
        shadowColor: AppColors.polaroidShadow,
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onSelected == null ? null : () => onSelected(value),
          child: Container(
            // 42 px del mockup, subido a 44 para el toque; 56 con subtítulo.
            constraints: BoxConstraints(
              minHeight: subtitleOf == null ? 44 : 56,
            ),
            alignment: Alignment.center,
            child: _texts(context, value, isSelected),
          ),
        ),
      ),
    );
  }

  Widget _texts(BuildContext context, T value, bool isSelected) {
    final textTheme = Theme.of(context).textTheme;
    final label = Text(
      labelOf(value),
      style: textTheme.labelSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: isSelected ? AppColors.textPrimary : AppColors.label,
      ),
    );
    final subtitleOf = this.subtitleOf;
    if (subtitleOf == null) return label;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        label,
        Text(
          subtitleOf(value),
          style: textTheme.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
