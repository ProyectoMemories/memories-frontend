import 'package:flutter/material.dart';

import '../../repositories/albums_repository.dart';
import '../theme/app_colors.dart';
import 'album_tags_sheet.dart';

/// La categoría, las etiquetas `#cusco` y "+ Etiqueta" en una fila
/// (HU-06, HU-07, design.md §8.3).
class AlbumCategoryAndTags extends StatelessWidget {
  const AlbumCategoryAndTags(this.album, {super.key});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final tags = album.tags;
    // La categoría a lo ancho (como en A1); debajo, centradas, las etiquetas
    // en una sola línea (que salta si no caben) y "+ Etiqueta".
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CategoryChip(album.category.label),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 6),
          Semantics(
            container: true,
            label: 'Etiquetas: ${tags.map((tag) => tag.name).join(', ')}',
            excludeSemantics: true,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [for (final tag in tags) _TagText(tag.name)],
            ),
          ),
        ],
        if (album.canTag) ...[
          const SizedBox(height: 6),
          Center(
            child: _AddTagButton(
              onPressed: () => showAlbumTagsSheet(context, album.id),
            ),
          ),
        ],
      ],
    );
  }
}

class _TagText extends StatelessWidget {
  const _TagText(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Center(
        widthFactor: 1,
        child: Text(
          '#$name',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
        ),
      ),
    );
  }
}

/// Se ve de 28 px como la categoría; se toca en 44 px (accesibilidad).
class _AddTagButton extends StatelessWidget {
  const _AddTagButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // El lector de pantalla oye "Agregar etiqueta", no "más, Etiqueta".
    return Semantics(
      container: true,
      button: true,
      label: 'Agregar etiqueta',
      onTap: onPressed,
      excludeSemantics: true,
      child: InkWell(
        onTap: onPressed,
        customBorder: const StadiumBorder(),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          child: Container(
            constraints: const BoxConstraints(minHeight: 28),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(
                side: BorderSide(color: AppColors.chipDashed, width: 1.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, size: 14, color: AppColors.chipText),
                const SizedBox(width: 4),
                Text(
                  'Etiqueta',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.chipText,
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.toastIcon,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
