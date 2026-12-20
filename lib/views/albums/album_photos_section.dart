import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/album_photos_view_model.dart';
import '../app_router.dart';
import '../widgets/load_more.dart';
import '../widgets/retry_message.dart';
import 'album_card.dart' show albumCoverColor;
import 'photo_grid.dart';
import 'photo_order_button.dart';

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
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            // Sin leyenda: el pin sobre la miniatura se entiende solo y el
            // lector dice "con lugar guardado". A la derecha, el orden (P1).
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'FOTOS',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ),
                PhotoOrderButton(album: album),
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
          SliverPhotoGrid(
            albumId: album.id,
            photos: list.items,
            placeholder: albumCoverColor(album.category),
            hasMore: list.hasMore,
            onTap: (photo) =>
                context.push(AppRoutes.albumPhoto(album.id, photo.id)),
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
