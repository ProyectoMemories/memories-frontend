import 'package:flutter/material.dart';

import '../../repositories/photo.dart';
import '../theme/app_colors.dart';
import 'photo_map.dart';

/// El lugar de una foto (HU-21, HU-22, HU-24): el mapa pequeño con el pin y,
/// debajo, el nombre. Con [onChange] y [onRemove] suma "Cambiar" y la ✕
/// ("Subir fotos" y "Editar foto"); en "Foto" va sin botones.
class PhotoPlaceCard extends StatelessWidget {
  const PhotoPlaceCard({
    super.key,
    required this.location,
    required this.mapHeight,
    this.onChange,
    this.onRemove,
  });

  final PhotoLocation location;
  final double mapHeight;
  final VoidCallback? onChange;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final onChange = this.onChange;
    final onRemove = this.onRemove;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PhotoMap(
            point: (latitude: location.latitude, longitude: location.longitude),
            height: mapHeight,
            semanticLabel: 'Mapa de ${location.name}',
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(width: 4),
              const ExcludeSemantics(
                child: Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  location.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (onChange != null) ...[
                const SizedBox(width: 8),
                ActionChip(
                  label: const Text('Cambiar'),
                  onPressed: onChange,
                  backgroundColor: AppColors.iconTile,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.chipText,
                  ),
                ),
              ],
              if (onRemove != null)
                IconButton(
                  tooltip: 'Quitar lugar',
                  onPressed: onRemove,
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                  icon: const Icon(Icons.close, color: AppColors.danger),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
