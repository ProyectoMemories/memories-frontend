import 'package:flutter/material.dart';

import '../../repositories/albums_repository.dart';
import '../theme/app_colors.dart';
import 'album_category_and_tags.dart';
import 'album_dates_text.dart';

/// Encabezado del álbum (HU-03, HU-06): categoría, etiquetas, nombre, mi
/// rol, fecha y descripción. [action] ("Subir fotos" y "Escribir") va a
/// todo el ancho debajo en el teléfono y a la derecha del nombre en PC
/// (design.md §12.4).
class AlbumHeader extends StatelessWidget {
  const AlbumHeader({super.key, required this.album, this.action});

  final Album album;
  final Widget? action;

  /// Desde este ancho el botón va junto al nombre, como en W4Album.
  static const _wideFrom = 600.0;
  static const _wideActionWidth = 340.0;

  String get _meta {
    final role = switch (album.role) {
      AlbumRole.owner => 'Eres dueño',
      AlbumRole.editor => 'Eres editor',
      AlbumRole.viewer => 'Eres lector',
    };
    final dates = album.dates;
    return dates == null ? role : '$role · ${albumDatesText(dates)}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final description = album.description;
    final action = this.action;
    final title = Semantics(
      header: true,
      child: Text(album.name, style: textTheme.headlineMedium),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideFrom;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AlbumCategoryAndTags(album),
            const SizedBox(height: 6),
            if (wide && action != null)
              Row(
                children: [
                  Expanded(child: title),
                  const SizedBox(width: 16),
                  // Los botones del tema llenan el ancho: aquí, uno fijo.
                  SizedBox(width: _wideActionWidth, child: action),
                ],
              )
            else
              title,
            const SizedBox(height: 6),
            Semantics(
              label: album.dates == null
                  ? null
                  : _meta.replaceFirst(
                      albumDatesText(album.dates!),
                      albumDatesSpoken(album.dates!),
                    ),
              excludeSemantics: album.dates != null,
              child: Text(_meta, style: textTheme.bodySmall),
            ),
            if (description != null) ...[
              const SizedBox(height: 14),
              _DescriptionCard(description),
            ],
            if (!wide && action != null) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        );
      },
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontFamily: AppFonts.titles,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
