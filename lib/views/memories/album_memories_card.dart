import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';

/// "Recuerdos · N" entre el encabezado del álbum y "Fotos · Textos" (M1c):
/// lleva a la página de recuerdos. Con el fondo y el radio de las tarjetas
/// de texto.
class AlbumMemoriesCard extends StatelessWidget {
  const AlbumMemoriesCard({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hint = album.canGenerate
        ? 'Ver y generar recuerdos'
        : 'Ver los recuerdos';
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label: 'Recuerdos, ${album.memoryCount}. $hint',
        child: InkWell(
          onTap: () => context.push(AppRoutes.albumMemories(album.id)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.iconTile,
                  child: Icon(
                    Icons.auto_stories_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recuerdos · ${album.memoryCount}',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(hint, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
