import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/memories_repository.dart';
import '../../view_models/memories/memory_draft_view_model.dart';
import '../albums/album_card.dart' show albumCoverColor;
import '../albums/photo_grid.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_error_text.dart';
import '../widgets/max_width_box.dart';

/// Ayuda del paso 2 cuando hay fotos y textos (RN-95).
/// Cómo se ordena, con la misma forma que la ayuda del álbum.
const orderItemsHint =
    'Arrastra para cambiar el orden (en el teléfono, mantén apretado '
    'primero).';

const textsJoinPhotosHint =
    'Se reparten parejo entre las fotos, en este orden.';

/// Paso 2 de "Generar recuerdo" (HU-03, V4Generar2): el título y lo elegido,
/// que se ordena arrastrando (o con las acciones de mover del lector).
class OrderItemsStep extends ConsumerStatefulWidget {
  const OrderItemsStep({super.key, required this.album});

  final Album album;

  @override
  ConsumerState<OrderItemsStep> createState() => _OrderItemsStepState();
}

class _OrderItemsStepState extends ConsumerState<OrderItemsStep> {
  // Empieza con lo que ya se escribió: volver al paso 1 no lo borra.
  late final _title = TextEditingController(
    text: ref.read(memoryDraftProvider(widget.album.id)).title,
  );

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final albumId = widget.album.id;
    final draft = ref.watch(memoryDraftProvider(albumId));
    final viewModel = ref.read(memoryDraftProvider(albumId).notifier);
    final textTheme = Theme.of(context).textTheme;
    final photos = draft.photos;
    final texts = draft.texts;
    final enabled = !draft.isSending;
    Widget label(String text, {String? hint}) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: textTheme.labelMedium),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(hint, style: textTheme.bodySmall),
          ],
        ],
      ),
    );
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
                          'Ordénalo y ponle título',
                          style: textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        label: 'Título',
                        controller: _title,
                        onChanged: viewModel.setTitle,
                        enabled: enabled,
                        maxLength: maxMemoryTitleLength,
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 4),
                      // Una frase de 13 px, como la ayuda de ordenar del álbum.
                      Text(orderItemsHint, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                // Fotos y textos se ordenan cada uno en su lista (D110).
                if (photos.isNotEmpty) ...[
                  SliverToBoxAdapter(child: label('FOTOS · ${photos.length}')),
                  SliverReorderableList(
                    itemCount: photos.length,
                    onReorderItem: viewModel.movePhoto,
                    itemBuilder: (context, index) => _EntryRow(
                      key: ValueKey(photos[index].id),
                      album: widget.album,
                      entry: photos[index],
                      index: index,
                      enabled: enabled,
                    ),
                  ),
                ],
                if (texts.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: label(
                      'TEXTOS SUELTOS · ${texts.length}',
                      hint: draft.textsJoinPhotos ? textsJoinPhotosHint : null,
                    ),
                  ),
                  SliverReorderableList(
                    itemCount: texts.length,
                    onReorderItem: viewModel.moveText,
                    itemBuilder: (context, index) => _EntryRow(
                      key: ValueKey(texts[index].id),
                      album: widget.album,
                      entry: texts[index],
                      index: index,
                      enabled: enabled,
                      photoNumber: draft.photoNumberOfText(index),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryRow extends ConsumerWidget {
  const _EntryRow({
    super.key,
    required this.album,
    required this.entry,
    required this.index,
    required this.enabled,
    this.photoNumber,
  });

  final Album album;
  final DraftEntry entry;
  final int index;
  final bool enabled;

  /// En un texto suelto, la foto con la que sale (RN-95).
  final int? photoNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(memoryDraftProvider(album.id).notifier);
    final textTheme = Theme.of(context).textTheme;
    final (kind, quote) = _describe(entry, photoNumber);
    final row = Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              child: Text(
                '${index + 1}',
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox.square(dimension: 52, child: _Thumbnail(album, entry)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kind,
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (quote != null)
                    Text(
                      quoted(quote),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: quoteStyle(13).copyWith(height: 1.35),
                    )
                  else
                    Text('Sin texto', style: textTheme.labelSmall),
                  ?_textToggle(viewModel),
                ],
              ),
            ),
            ReorderableDragStartListener(
              index: index,
              enabled: enabled,
              child: const SizedBox.square(
                dimension: 44,
                child: Icon(
                  Icons.drag_indicator,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      // La lista ya da al lector "Mover hacia arriba", "hacia abajo", "al
      // principio" y "al final", en español.
      child: ReorderableDelayedDragStartListener(
        index: index,
        enabled: enabled,
        child: row,
      ),
    );
  }

  /// "Quitar texto" o "Poner texto" (P3), solo en una foto que tiene uno.
  Widget? _textToggle(MemoryDraftViewModel viewModel) {
    final entry = this.entry;
    if (entry is! DraftPhoto || entry.photo.description == null) return null;
    final withText = entry.withText;
    return TextButton(
      onPressed: enabled
          ? () => viewModel.setWithText(entry.id, withText: !withText)
          : null,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(withText ? 'Quitar texto' : 'Poner texto'),
    );
  }

  static (String, String?) _describe(DraftEntry entry, int? photoNumber) =>
      switch (entry) {
        DraftPhoto(withText: true, :final photo) => (
          'Foto con texto',
          photo.description?.text,
        ),
        DraftPhoto() => ('Foto', null),
        DraftText(:final text) => (
          photoNumber == null
              ? 'Texto suelto'
              : 'Texto suelto · va con la foto $photoNumber',
          text.text,
        ),
      };
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail(this.album, this.entry);

  final Album album;
  final DraftEntry entry;

  @override
  Widget build(BuildContext context) => switch (entry) {
    DraftPhoto(:final photo) => PhotoThumbnail(
      albumId: album.id,
      photo: photo,
      placeholder: albumCoverColor(album.category),
    ),
    DraftText() => DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.iconTile,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(Icons.notes, color: AppColors.primary),
    ),
  };
}

/// Pie del paso 2 (V4Generar2): qué saldrá y "Generar recuerdo".
class OrderItemsFooter extends ConsumerWidget {
  const OrderItemsFooter({
    super.key,
    required this.albumId,
    required this.onGenerate,
  });

  final String albumId;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(memoryDraftProvider(albumId));
    final textTheme = Theme.of(context).textTheme;
    final strong = textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
    );
    final isBook = draft.type == MemoryType.book;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isBook ? Icons.auto_stories_outlined : Icons.grid_view,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: isBook
                      ? [
                          const TextSpan(
                            text: 'Tiene textos: se generará como ',
                          ),
                          TextSpan(text: 'libro', style: strong),
                          TextSpan(
                            text: ', de al menos ${_pages(draft.minPages)}',
                          ),
                        ]
                      : [
                          const TextSpan(text: 'Solo fotos: se generará como '),
                          TextSpan(text: 'collage', style: strong),
                        ],
                ),
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Un recuerdo no se puede editar después.',
          textAlign: TextAlign.center,
          style: textTheme.labelSmall,
        ),
        FormMessage(draft.errorMessage),
        const SizedBox(height: 10),
        PrimaryButton(
          label: 'Generar recuerdo',
          isLoading: draft.isSending,
          onPressed: draft.canGenerate ? onGenerate : null,
        ),
      ],
    );
  }

  static String _pages(int count) => count == 1 ? '1 página' : '$count páginas';
}
