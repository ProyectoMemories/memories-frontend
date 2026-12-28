import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/album_texts_view_model.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../widgets/load_more.dart';
import '../widgets/retry_message.dart';
import 'text_card.dart';
import 'text_options_sheet.dart';

/// "TEXTOS SUELTOS · N" y sus tarjetas (HU-41, design.md §18.5). Va antes
/// de las fotos (P1) y no se ve si el álbum no tiene textos sueltos.
class AlbumTextsSection extends ConsumerWidget {
  const AlbumTextsSection({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = album.standaloneTextCount;
    // Sin textos no se pide la lista: el conteo viene con el álbum (P2).
    if (count == 0) return const SliverToBoxAdapter(child: SizedBox.shrink());
    final state = ref.watch(albumTextsProvider(album.id));
    final viewModel = ref.read(albumTextsProvider(album.id).notifier);
    final list = state.isReloading ? null : state.value;
    final me = ref.watch(myProfileProvider).value?.username;
    final Widget body;
    if (state.hasError && !state.isLoading) {
      body = RetryMessage(
        message: 'No pudimos cargar los textos.',
        onRetry: viewModel.reload,
        inline: true,
      );
    } else if (list == null) {
      body = const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando los textos',
          ),
        ),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, text) in list.items.indexed) ...[
            if (index > 0) const SizedBox(height: 8),
            TextCard(
              text: text,
              me: me,
              onTap: text.canChange || text.canDelete
                  ? () => showTextOptionsSheet(context, album.id, text)
                  : null,
            ),
          ],
          if (list.hasMore)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: LoadMore(
                hasMore: true,
                isLoading: list.isLoadingMore,
                failed: list.loadMoreFailed,
                onLoadMore: viewModel.loadMore,
                loadingLabel: 'Cargando más textos',
                failedMessage: 'No pudimos cargar más textos.',
              ),
            ),
        ],
      );
    }
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Semantics(
                header: true,
                child: Text(
                  'TEXTOS SUELTOS · $count',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
            body,
          ],
        ),
      ),
    );
  }
}
