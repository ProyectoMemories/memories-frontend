import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/photo.dart';
import '../../view_models/albums/photo_images.dart';
import '../theme/app_colors.dart';
import 'photo_date_text.dart';

/// Cuadrícula de miniaturas (HU-18, design.md §12.4): 3 columnas de 104 px
/// en el teléfono; en PC, celdas de 150 px que llenan el ancho (W4Album).
class SliverPhotoGrid extends StatelessWidget {
  const SliverPhotoGrid({
    super.key,
    required this.albumId,
    required this.photos,
    required this.placeholder,
    required this.hasMore,
    required this.onTap,
    this.tapHint = 'Abrir',
  });

  final String albumId;
  final List<Photo> photos;

  /// Color del álbum mientras llega cada miniatura.
  final Color placeholder;

  /// Si faltan páginas, el total no se sabe (la API no lo da, P5): la
  /// miniatura no dice "4 de 30".
  final bool hasMore;
  final void Function(Photo photo) onTap;

  /// Lo que el lector de pantalla dice que hace el toque.
  final String tapHint;

  static const _wideFrom = 600.0;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.crossAxisExtent >= _wideFrom;
        return SliverGrid.builder(
          gridDelegate: wide
              ? const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 150,
                  mainAxisExtent: 150,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                )
              : const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisExtent: 104,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                ),
          itemCount: photos.length,
          itemBuilder: (context, index) {
            final photo = photos[index];
            return PhotoTile(
              albumId: albumId,
              photo: photo,
              placeholder: placeholder,
              position: hasMore ? null : '${index + 1} de ${photos.length}',
              tapHint: tapHint,
              onTap: () => onTap(photo),
            );
          },
        );
      },
    );
  }
}

/// Una miniatura: recortada para llenar la celda, con el color del álbum
/// mientras llega y un ícono si falla (la foto se puede seguir abriendo).
class PhotoTile extends ConsumerWidget {
  const PhotoTile({
    super.key,
    required this.albumId,
    required this.photo,
    required this.placeholder,
    required this.onTap,
    this.position,
    this.tapHint = 'Abrir',
  });

  final String albumId;
  final Photo photo;
  final Color placeholder;
  final VoidCallback onTap;

  /// "4 de 30" para el lector de pantalla, si se sabe el total.
  final String? position;
  final String tapHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(photoImagesProvider).thumbnail(albumId, photo.id);
    return Semantics(
      button: true,
      label: [
        photoSpokenLabel(photo.takenOn),
        if (photo.location != null) 'con lugar',
        ?position,
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      onTapHint: tapHint,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Se ve mientras la miniatura llega.
            ColoredBox(color: placeholder),
            Image(
              image: image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.surface,
                  size: 22,
                ),
              ),
            ),
            if (photo.location != null)
              const Positioned(right: 6, bottom: 6, child: _PlaceBadge()),
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap),
            ),
          ],
        ),
      ),
    );
  }
}

/// Insignia de una foto con lugar (HU-22, V4Album): círculo de 24 px con el
/// pin.
class _PlaceBadge extends StatelessWidget {
  const _PlaceBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.location_on_outlined,
        size: 14,
        color: AppColors.primary,
      ),
    );
  }
}

/// "lugar" junto a "FOTOS": explica la insignia de la cuadrícula.
class PlaceLegend extends StatelessWidget {
  const PlaceLegend({super.key});

  @override
  Widget build(BuildContext context) {
    // El lector ya dice "con lugar" en cada foto.
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.location_on_outlined,
            size: 13,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 3),
          Text(
            'lugar',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
