import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Una fila de "Lugar de la foto" (V4CambiarLugar): pin, nombre y detalle;
/// la elegida con ✓. Sin [onTap] es solo información ("Lugar sin nombre").
class PlaceResultRow extends StatelessWidget {
  const PlaceResultRow({
    super.key,
    required this.name,
    required this.detail,
    required this.selected,
    this.onTap,
    this.muted = false,
  });

  final String name;
  final String? detail;
  final bool selected;
  final VoidCallback? onTap;

  /// "Lugar sin nombre": el nombre en gris.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final detail = this.detail;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: [name, if (detail != null && detail.isNotEmpty) detail].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: muted
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (detail != null && detail.isNotEmpty)
                      Text(
                        detail,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected) ...[const SizedBox(width: 10), const _Check()],
            ],
          ),
        ),
      ),
    );
  }
}

/// Cuadro de 24 px en `primary` (radio 7) con ✓.
class _Check extends StatelessWidget {
  const _Check();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(7),
      ),
      child: const Icon(Icons.check, size: 16, color: AppColors.onPrimary),
    );
  }
}
