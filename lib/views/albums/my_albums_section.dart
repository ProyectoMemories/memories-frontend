import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/my_albums_view_model.dart';
import '../app_router.dart';
import '../home_view.dart';
import '../widgets/app_buttons.dart';
import '../widgets/load_more.dart';
import '../widgets/retry_message.dart';
import 'album_card.dart';

/// Lo que va bajo "Tus álbumes" en Inicio (HU-01, design.md §4): las
/// secciones, o carga, error o vacío.
class MyAlbumsSection extends ConsumerWidget {
  const MyAlbumsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myAlbumsProvider);
    // Una recarga que falla no deja la lista vieja sin aviso.
    if (state.hasError && !state.isLoading) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: RetryMessage(
          message: 'No pudimos cargar tus álbumes.',
          onRetry: ref.read(myAlbumsProvider.notifier).reload,
        ),
      );
    }
    // Después de crear o borrar (refresh) se sigue viendo la lista de antes
    // hasta que llegue la nueva. Si cambió la sesión (reload), la de antes es
    // de otra cuenta y no se muestra (RNF-02).
    final list = state.isReloading ? null : state.value;
    if (list == null) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: CircularProgressIndicator(semanticsLabel: 'Cargando álbumes'),
        ),
      );
    }
    if (list.items.isEmpty) return const _Empty();
    final viewModel = ref.read(myAlbumsProvider.notifier);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      sliver: SliverList.list(
        children: [
          if (list.owned.isNotEmpty) _Section('MIS ÁLBUMES', list.owned),
          if (list.shared.isNotEmpty) ...[
            if (list.owned.isNotEmpty) const SizedBox(height: 20),
            _Section('COMPARTIDOS CONMIGO', list.shared),
          ],
          const SizedBox(height: 12),
          LoadMore(
            hasMore: list.hasMore,
            isLoading: list.isLoadingMore,
            failed: list.loadMoreFailed,
            onLoadMore: viewModel.loadMore,
            loadingLabel: 'Cargando más álbumes',
            failedMessage: 'No pudimos cargar más álbumes.',
          ),
        ],
      ),
    );
  }
}

/// Una etiqueta ("MIS ÁLBUMES") y su cuadrícula: 2 columnas en el teléfono y
/// 3 en PC, como W4Inicio.
class _Section extends StatelessWidget {
  const _Section(this.title, this.albums);

  final String title;
  final List<Album> albums;

  static const _wideFrom = 600.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.labelMedium),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= _wideFrom;
            return _Grid(
              albums: albums,
              columns: wide ? 3 : 2,
              coverHeight: wide ? 150 : 104,
            );
          },
        ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({
    required this.albums,
    required this.columns,
    required this.coverHeight,
  });

  final List<Album> albums;
  final int columns;
  final double coverHeight;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < albums.length; start += columns) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 16));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = start; i < start + columns; i++) ...[
              if (i > start) const SizedBox(width: 14),
              Expanded(
                child: i < albums.length ? _card(context, i) : const SizedBox(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _card(BuildContext context, int index) {
    final album = albums[index];
    return AlbumCard(
      album: album,
      index: index,
      coverHeight: coverHeight,
      onTap: () => context.push(AppRoutes.album(album.id)),
    );
  }
}

/// Sin álbumes todavía (propuesta aprobada: el mockup no tiene este caso).
class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Todavía no tienes álbumes.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Crear mi primer álbum',
              icon: Icons.add,
              onPressed: () => openNewAlbum(context),
            ),
          ],
        ),
      ),
    );
  }
}
