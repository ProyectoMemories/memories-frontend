import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/album_photos_view_model.dart';
import '../../view_models/albums/album_texts_view_model.dart';
import '../../view_models/memories/memory_draft_view_model.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../albums/album_card.dart' show albumCoverColor;
import '../albums/photo_grid.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_segmented.dart';
import '../widgets/form_error_text.dart';
import '../widgets/load_more.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'choosable_tiles.dart';

const photoLimitMessage = 'Puedes elegir hasta $maxPhotosPerMemory fotos.';

enum _Source { photos, texts }

/// Paso 1 de "Generar recuerdo" (HU-02, V4Generar1 y V4Generar1Textos):
/// las fotos y los textos sueltos del álbum para elegir.
class ChooseItemsStep extends StatefulWidget {
  const ChooseItemsStep({super.key, required this.album});

  final Album album;

  @override
  State<ChooseItemsStep> createState() => _ChooseItemsStepState();
}

class _ChooseItemsStepState extends State<ChooseItemsStep> {
  _Source _source = _Source.photos;

  @override
  Widget build(BuildContext context) {
    final album = widget.album;
    final hasTexts = album.standaloneTextCount > 0;
    final textTheme = Theme.of(context).textTheme;
    return CenteredScrollArea(
      builder: (context, side, _) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20 + side, 12, 20 + side, 24),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Elige qué cuenta el momento',
                          style: textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Del álbum ${album.name}. Hasta $maxPhotosPerMemory '
                        'fotos.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      if (hasTexts) ...[
                        _SourceSelector(
                          album: album,
                          selected: _source,
                          onSelected: (source) =>
                              setState(() => _source = source),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
                if (_source == _Source.texts && hasTexts)
                  _TextsList(albumId: album.id)
                else ...[
                  if (hasTexts)
                    SliverToBoxAdapter(
                      child: _TextsNotice(
                        album: album,
                        onOpen: () => setState(() => _source = _Source.texts),
                      ),
                    ),
                  _PhotosGrid(album: album, hasTexts: hasTexts),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Fotos · 38 / Textos sueltos · 3". El total de fotos solo se sabe cuando
/// ya están todas: la API no lo da (P5 de A4a).
class _SourceSelector extends ConsumerWidget {
  const _SourceSelector({
    required this.album,
    required this.selected,
    required this.onSelected,
  });

  final Album album;
  final _Source selected;
  final ValueChanged<_Source> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(albumPhotosProvider(album.id)).value;
    final photosLabel = photos == null || photos.hasMore
        ? 'Fotos'
        : 'Fotos · ${photos.items.length}';
    return AppSegmented<_Source>(
      values: _Source.values,
      selected: selected,
      labelOf: (source) => switch (source) {
        _Source.photos => photosLabel,
        _Source.texts => 'Textos sueltos · ${album.standaloneTextCount}',
      },
      onSelected: onSelected,
    );
  }
}

/// "Tienes 3 textos sueltos." y, si las hay, qué fotos ya traen el suyo.
class _TextsNotice extends ConsumerWidget {
  const _TextsNotice({required this.album, required this.onOpen});

  final Album album;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final numbers = ref.watch(
      memoryDraftProvider(album.id)
          .select((draft) => draft.photosWithTextNumbers),
    );
    final count = album.standaloneTextCount;
    final texts = count == 1 ? '1 texto suelto' : '$count textos sueltos';
    final withText = switch (numbers) {
      [] => '',
      [final one] => ' La foto $one ya trae su descripción.',
      _ => ' Las fotos ${_list(numbers)} ya traen su descripción.',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              children: [
                const Icon(Icons.notes, size: 20, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tienes $texts.$withText',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.label),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// "1, 2 y 3".
  static String _list(List<int> numbers) =>
      '${numbers.sublist(0, numbers.length - 1).join(', ')} y '
      '${numbers.last}';
}

class _PhotosGrid extends ConsumerWidget {
  const _PhotosGrid({required this.album, required this.hasTexts});

  final Album album;
  final bool hasTexts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumPhotosProvider(album.id));
    final viewModel = ref.read(albumPhotosProvider(album.id).notifier);
    final list = state.isReloading ? null : state.value;
    final draft = ref.watch(memoryDraftProvider(album.id));
    final choose = ref.read(memoryDraftProvider(album.id).notifier);
    if (state.hasError && !state.isLoading) {
      return SliverToBoxAdapter(
        child: RetryMessage(
          message: 'No pudimos cargar las fotos.',
          onRetry: viewModel.reload,
          inline: true,
        ),
      );
    }
    if (list == null) return const _Loading('Cargando las fotos');
    if (list.items.isEmpty) {
      return SliverToBoxAdapter(
        child: Text(
          hasTexts
              ? 'Este álbum todavía no tiene fotos.'
              : 'Este álbum todavía no tiene fotos ni textos.',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverLayoutBuilder(
          builder: (context, constraints) => SliverGrid.builder(
            gridDelegate: photoGridDelegate(constraints.crossAxisExtent),
            itemCount: list.items.length,
            itemBuilder: (context, index) {
              final photo = list.items[index];
              return ChoosablePhotoTile(
                albumId: album.id,
                photo: photo,
                number: draft.numberOf(photo.id),
                placeholder: albumCoverColor(album.category),
                onTap: () => choose.togglePhoto(photo),
              );
            },
          ),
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
    );
  }
}

class _TextsList extends ConsumerWidget {
  const _TextsList({required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumTextsProvider(albumId));
    final viewModel = ref.read(albumTextsProvider(albumId).notifier);
    final list = state.isReloading ? null : state.value;
    final draft = ref.watch(memoryDraftProvider(albumId));
    final choose = ref.read(memoryDraftProvider(albumId).notifier);
    final me = ref.watch(myProfileProvider).value?.username;
    if (state.hasError && !state.isLoading) {
      return SliverToBoxAdapter(
        child: RetryMessage(
          message: 'No pudimos cargar los textos.',
          onRetry: viewModel.reload,
          inline: true,
        ),
      );
    }
    if (list == null) return const _Loading('Cargando los textos');
    return SliverList.list(
      children: [
        for (final (index, text) in list.items.indexed) ...[
          if (index > 0) const SizedBox(height: 8),
          ChoosableTextCard(
            text: text,
            me: me,
            selected: draft.numberOf(text.id) != null,
            onTap: () => choose.toggleText(text),
          ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: LoadMore(
            hasMore: list.hasMore,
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
}

class _Loading extends StatelessWidget {
  const _Loading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator(semanticsLabel: label)),
    ),
  );
}

/// Pie del paso 1: cuánto se eligió y "Siguiente".
class ChooseItemsFooter extends ConsumerWidget {
  const ChooseItemsFooter({super.key, required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(memoryDraftProvider(albumId));
    final texts = draft.textCount == 1
        ? '1 texto suelto'
        : '${draft.textCount} textos sueltos';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            '${draft.photoCount} de $maxPhotosPerMemory fotos · $texts',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (draft.photoLimitReached)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: FormErrorText(photoLimitMessage),
          ),
        const SizedBox(height: 10),
        PrimaryButton(
          label: 'Siguiente',
          onPressed: draft.isEmpty
              ? null
              : ref.read(memoryDraftProvider(albumId).notifier).next,
        ),
      ],
    );
  }
}
