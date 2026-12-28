import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/photo.dart';
import '../../view_models/albums/album_photos_view_model.dart';
import '../../view_models/albums/photo_arrangement_view_model.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/load_more.dart';
import '../widgets/retry_message.dart';
import 'album_card.dart' show albumCoverColor;
import 'photo_grid.dart';
import 'reorderable_photo_grid.dart';

/// "FOTOS" y la cuadrícula del álbum, o carga, error o vacío (HU-18,
/// design.md §12.4). El encabezado sigue visible aunque esto falle.
class AlbumPhotosSection extends ConsumerWidget {
  const AlbumPhotosSection({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumPhotosProvider(album.id));
    final viewModel = ref.read(albumPhotosProvider(album.id).notifier);
    final list = state.isReloading ? null : state.value;
    final canArrange = album.canArrange && (list?.items.length ?? 0) > 1;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'FOTOS',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                const Spacer(),
                // P3: con dos íconos posibles, la leyenda dice cuál es cuál.
                // El lector ya oye "con texto" y "con lugar guardado".
                if (list != null) _Legend(list.items),
              ],
            ),
          ),
        ),
        if (state.hasError && !state.isLoading)
          SliverToBoxAdapter(
            child: RetryMessage(
              message: 'No pudimos cargar las fotos.',
              onRetry: viewModel.reload,
              inline: true,
            ),
          )
        else if (list == null)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Cargando las fotos',
                ),
              ),
            ),
          )
        else if (list.items.isEmpty)
          SliverToBoxAdapter(child: _Empty(canUpload: album.canUpload))
        else ...[
          if (canArrange)
            _ArrangeableGrid(album: album, list: list)
          else
            SliverPhotoGrid(
              albumId: album.id,
              photos: list.items,
              placeholder: albumCoverColor(album.category),
              hasMore: list.hasMore,
              onTap: (photo) => _open(context, album.id, photo),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: LoadMore(
                hasMore: list.hasMore,
                isLoading: list.isLoadingMore,
                failed: list.loadMoreFailed,
                onLoadMore: viewModel.loadMore,
                loadingLabel: 'Cargando más fotos',
                failedMessage: 'No pudimos cargar más fotos.',
              ),
            ),
          ),
        ],
      ],
    );
  }
}

void _open(BuildContext context, String albumId, Photo photo) =>
    context.push(AppRoutes.albumPhoto(albumId, photo.id));

/// Dueño y editores ordenan arrastrando en la misma cuadrícula (D104). El
/// orden nuevo se ve al momento y se guarda con el pie del álbum.
class _ArrangeableGrid extends ConsumerWidget {
  const _ArrangeableGrid({required this.album, required this.list});

  final Album album;
  final PhotoList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arrangement = ref.watch(photoArrangementProvider(album.id));
    final viewModel = ref.read(photoArrangementProvider(album.id).notifier);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.betweenFields),
            child: Text(
              'Arrastra una foto para cambiarla de lugar (en el teléfono, '
              'mantenla apretada primero).',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        SliverReorderablePhotoGrid(
          albumId: album.id,
          photos: arrangement.arrange(list.items),
          placeholder: albumCoverColor(album.category),
          hasMore: list.hasMore,
          enabled: !arrangement.isSaving,
          onMove: viewModel.move,
          onTap: (photo) => _open(context, album.id, photo),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.canUpload});

  final bool canUpload;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text('Todavía no hay fotos.', style: style),
          if (canUpload) ...[
            const SizedBox(height: 4),
            Text(
              'Sube la primera con «Subir fotos».',
              style: style,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// "texto · lugar" con sus íconos (V4TextoGuardado), solo con lo que tienen
/// las fotos cargadas.
class _Legend extends StatelessWidget {
  const _Legend(this.photos);

  final List<Photo> photos;

  @override
  Widget build(BuildContext context) {
    final items = [
      if (photos.any((photo) => photo.description != null))
        (Icons.notes, 'texto'),
      if (photos.any((photo) => photo.location != null))
        (Icons.location_on_outlined, 'lugar'),
    ];
    final style = Theme.of(context).textTheme.labelSmall;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (index, (icon, label)) in items.indexed) ...[
            if (index > 0) const SizedBox(width: 10),
            Icon(icon, size: 13, color: style?.color),
            const SizedBox(width: 3),
            Text(label, style: style),
          ],
        ],
      ),
    );
  }
}
