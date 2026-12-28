import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/photo.dart';
import '../../view_models/albums/photo_images.dart';
import '../theme/app_colors.dart';
import 'photo_date_text.dart';

/// Medidas de la cuadrícula (HU-18, design.md §12.4): 3 columnas de 104 px
/// en el teléfono; en PC, celdas de 150 px que llenan el ancho (W4Album).
/// Las usan el álbum (también la cuadrícula que se arrastra) y "Elegir
/// portada".
SliverGridDelegate photoGridDelegate(double width) => width >= 600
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
      );

/// Lo que el lector dice de una miniatura: la fecha y sus insignias, "Foto
/// del 12 de marzo de 2026, con texto, con lugar guardado".
String photoTileSpokenLabel(Photo photo) => [
  photoSpokenLabel(photo.takenOn),
  if (photo.description != null) 'con texto',
  if (photo.location != null) 'con lugar guardado',
].join(', ');

/// Cuadrícula de miniaturas del álbum.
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

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        return SliverGrid.builder(
          gridDelegate: photoGridDelegate(constraints.crossAxisExtent),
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

/// Una miniatura que se toca para abrirla (o elegirla de portada).
class PhotoTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: [photoTileSpokenLabel(photo), ?position].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      onTapHint: tapHint,
      child: PhotoThumbnail(
        albumId: albumId,
        photo: photo,
        placeholder: placeholder,
        overlay: Material(
          type: MaterialType.transparency,
          child: InkWell(onTap: onTap),
        ),
      ),
    );
  }
}

/// La miniatura sola: recortada para llenar la celda, con el color del
/// álbum mientras llega, un ícono si falla y la insignia si tiene lugar.
class PhotoThumbnail extends ConsumerWidget {
  const PhotoThumbnail({
    super.key,
    required this.albumId,
    required this.photo,
    required this.placeholder,
    this.overlay,
  });

  final String albumId;
  final Photo photo;
  final Color placeholder;

  /// Encima de todo: el toque de [PhotoTile].
  final Widget? overlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(photoImagesProvider).thumbnail(albumId, photo.id);
    final overlay = this.overlay;
    return ClipRRect(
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
          // El texto abajo a la izquierda y el lugar a la derecha (A5).
          if (photo.description != null)
            const Positioned(
              left: 6,
              bottom: 6,
              child: PhotoBadge(Icons.notes),
            ),
          if (photo.location != null)
            const Positioned(
              right: 6,
              bottom: 6,
              child: PhotoBadge(Icons.location_on_outlined),
            ),
          ?overlay,
        ],
      ),
    );
  }
}

/// Insignia de una miniatura (HU-22, HU-42, V4TextoGuardado): círculo de
/// 24 px con el ícono del lugar o del texto. También va en la leyenda.
class PhotoBadge extends StatelessWidget {
  const PhotoBadge(this.icon, {super.key, this.size = 24});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 14 / 24, color: AppColors.primary),
    );
  }
}
