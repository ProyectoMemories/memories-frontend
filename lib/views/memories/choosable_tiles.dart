import 'package:flutter/material.dart';

import '../../repositories/photos_repository.dart';
import '../albums/photo_grid.dart';
import '../albums/text_author.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Una foto del paso 1 (V4Generar1): con borde y su número si está elegida,
/// con un círculo vacío si no.
class ChoosablePhotoTile extends StatelessWidget {
  const ChoosablePhotoTile({
    super.key,
    required this.albumId,
    required this.photo,
    required this.number,
    required this.placeholder,
    required this.onTap,
  });

  final String albumId;
  final Photo photo;

  /// Su lugar en el recuerdo, o null si no está elegida.
  final int? number;
  final Color placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final number = this.number;
    return Semantics(
      button: true,
      selected: number != null,
      label: [
        photoTileSpokenLabel(photo),
        if (number != null) 'elegida, número $number',
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: PhotoThumbnail(
        albumId: albumId,
        photo: photo,
        placeholder: placeholder,
        overlay: Stack(
          fit: StackFit.expand,
          children: [
            if (number != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary, width: 3),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            Positioned(top: 6, right: 6, child: _Mark(number)),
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

/// El número de 26 px o el círculo vacío de 24 px, con borde blanco.
class _Mark extends StatelessWidget {
  const _Mark(this.number);

  final int? number;

  @override
  Widget build(BuildContext context) {
    final number = this.number;
    final size = number == null ? 24.0 : 26.0;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: number == null ? null : AppColors.primary,
        border: Border.all(color: AppColors.onPrimary, width: 2),
      ),
      child: number == null
          ? null
          : Text(
              '$number',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.onPrimary,
              ),
            ),
    );
  }
}

/// Un texto suelto del paso 1 (V4Generar1Textos): casilla, texto y autor.
class ChoosableTextCard extends StatelessWidget {
  const ChoosableTextCard({
    super.key,
    required this.text,
    required this.me,
    required this.selected,
    required this.onTap,
  });

  final Description text;
  final String? me;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      checked: selected,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: selected
              ? const BorderSide(color: AppColors.primary, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Box(selected: selected),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quoted(text.text),
                        style: quoteStyle(15),
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        textAuthor(text, me),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// La casilla de 24 px y radio 7 del mockup.
class _Box extends StatelessWidget {
  const _Box({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : null,
        borderRadius: BorderRadius.circular(7),
        border: selected
            ? null
            : Border.all(color: AppColors.chipDashed, width: 2),
      ),
      child: selected
          ? const Icon(Icons.check, size: 16, color: AppColors.onPrimary)
          : null,
    );
  }
}
