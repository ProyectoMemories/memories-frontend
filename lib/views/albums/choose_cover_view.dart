import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/photo.dart';
import '../../view_models/albums/album_cover_view_model.dart';
import '../../view_models/albums/album_photos_view_model.dart';
import '../../view_models/albums/album_view_model.dart';
import '../app_router.dart';
import '../widgets/app_toast.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/load_more.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'album_card.dart' show albumCoverColor;
import 'photo_grid.dart';

/// "Elegir portada" (HU-20): la misma cuadrícula del álbum; al tocar una
/// foto queda de portada y vuelve al álbum, que muestra el aviso.
class ChooseCoverView extends ConsumerWidget {
  const ChooseCoverView({super.key, required this.albumId});

  final String albumId;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.album(albumId));

  Future<void> _choose(BuildContext context, WidgetRef ref, Photo photo) async {
    final done = await ref
        .read(albumCoverProvider(albumId).notifier)
        .choose(photo.id);
    if (!context.mounted) return;
    if (done) return _back(context);
    final error = ref.read(albumCoverProvider(albumId)).errorMessage;
    if (error != null) showAppToast(context, error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(albumCoverProvider(albumId)).isSending;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        body: SafeArea(
          // La cuadrícula ocupa todo el ancho (su barra va al borde en PC).
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MaxWidthBox(
                child: AuthTopBar(
                  title: 'Elegir portada',
                  onBack: busy ? null : () => _back(context),
                ),
              ),
              if (busy)
                const LinearProgressIndicator(
                  semanticsLabel: 'Cambiando la portada',
                ),
              Expanded(
                child: AbsorbPointer(
                  absorbing: busy,
                  child: _Photos(
                    albumId: albumId,
                    onTap: (photo) => _choose(context, ref, photo),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Photos extends ConsumerWidget {
  const _Photos({required this.albumId, required this.onTap});

  final String albumId;
  final void Function(Photo photo) onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = ref.watch(albumProvider(albumId)).value;
    final state = ref.watch(albumPhotosProvider(albumId));
    final viewModel = ref.read(albumPhotosProvider(albumId).notifier);
    final list = state.value;
    final textTheme = Theme.of(context).textTheme;
    if (state.hasError && list == null) {
      return MaxWidthBox(
        child: RetryMessage(
          message: 'No pudimos cargar las fotos.',
          onRetry: viewModel.reload,
        ),
      );
    }
    if (album == null || list == null) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Cargando las fotos'),
      );
    }
    if (list.items.isEmpty) {
      return MaxWidthBox(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Todavía no hay fotos. Sube alguna o usa «Subir una imagen» en '
            '«Portada».',
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return CenteredScrollArea(
      builder: (context, side, _) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20 + side, 8, 20 + side, 24),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Toca la foto que quieres de portada.',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ),
                SliverPhotoGrid(
                  albumId: albumId,
                  photos: list.items,
                  placeholder: albumCoverColor(album.category),
                  hasMore: list.hasMore,
                  tapHint: 'Elegir de portada',
                  onTap: onTap,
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
            ),
          ),
        ],
      ),
    );
  }
}
