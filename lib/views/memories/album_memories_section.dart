import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/memories/album_memories_view_model.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../app_router.dart';
import '../widgets/card_grid.dart';
import '../widgets/load_more.dart';
import '../widgets/retry_message.dart';
import 'memory_card.dart';

/// La pestaña Recuerdos del álbum (HU-01, design.md §7): "RECUERDOS · N" y
/// sus tarjetas, o carga, error o vacío. El encabezado sigue visible.
class AlbumMemoriesSection extends ConsumerWidget {
  const AlbumMemoriesSection({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumMemoriesProvider(album.id));
    final viewModel = ref.read(albumMemoriesProvider(album.id).notifier);
    final list = state.isReloading ? null : state.value;
    final Widget body;
    if (state.hasError && !state.isLoading) {
      body = RetryMessage(
        message: 'No pudimos cargar los recuerdos.',
        onRetry: viewModel.reload,
        inline: true,
      );
    } else if (list == null) {
      body = const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando los recuerdos',
          ),
        ),
      );
    } else if (list.items.isEmpty) {
      body = _Empty(canGenerate: album.canGenerate);
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Grid(album: album, list: list),
          if (list.hasMore)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: LoadMore(
                hasMore: true,
                isLoading: list.isLoadingMore,
                failed: list.loadMoreFailed,
                onLoadMore: viewModel.loadMore,
                loadingLabel: 'Cargando más recuerdos',
                failedMessage: 'No pudimos cargar más recuerdos.',
              ),
            ),
        ],
      );
    }
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              header: true,
              // Como "TEXTOS SUELTOS · N". Sin los que fallaron (P6 del
              // backend).
              child: Text(
                'RECUERDOS · ${album.memoryCount}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
          body,
        ],
      ),
    );
  }
}

/// 2 columnas en el teléfono y 3 en PC (P9).
class _Grid extends ConsumerWidget {
  const _Grid({required this.album, required this.list});

  final Album album;
  final MemoryList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(myProfileProvider).value?.username;
    return LayoutBuilder(
      builder: (context, constraints) => CardGrid(
        itemCount: list.items.length,
        columns: constraints.maxWidth >= CardGrid.wideFrom ? 3 : 2,
        rowGap: 18,
        itemBuilder: (context, index) {
          final memory = list.items[index];
          return MemoryCard(
            albumId: album.id,
            memory: memory,
            index: index,
            me: me,
            onTap: () => context.push(AppRoutes.memory(album.id, memory.id)),
          );
        },
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.canGenerate});

  final bool canGenerate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text(
            'Todavía no hay recuerdos en este álbum.',
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (canGenerate)
            Text(
              'Elige fotos y textos y guarda el momento.',
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}
