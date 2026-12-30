import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/descriptions_repository.dart';
import '../../view_models/albums/album_texts_view_model.dart';
import '../../view_models/albums/text_arrangement_view_model.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../widgets/load_more.dart';
import '../widgets/retry_message.dart';
import 'photo_draggables.dart';
import 'text_card.dart';
import 'text_options_sheet.dart';

/// Ayuda sobre la lista cuando se puede ordenar (HU-48).
const arrangeTextsHint =
    'Arrastra un texto para cambiarlo de lugar (en el teléfono, mantenlo '
    'apretado primero).';

/// La pestaña Textos (M1c de memories): "TEXTOS SUELTOS · N" y sus tarjetas
/// (HU-41, design.md §18.5), o "Todavía no hay textos sueltos.". El dueño y
/// los editores los ordenan arrastrando, con 2 o más (HU-48, Pt5).
class AlbumTextsSection extends ConsumerWidget {
  const AlbumTextsSection({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = album.standaloneTextCount;
    final header = Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        header: true,
        child: Text(
          'TEXTOS SUELTOS · $count',
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ),
    );
    // Sin textos no se pide la lista: el conteo viene con el álbum (P2).
    if (count == 0) {
      return SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            _NoTexts(canWrite: album.canWrite),
          ],
        ),
      );
    }
    final state = ref.watch(albumTextsProvider(album.id));
    final viewModel = ref.read(albumTextsProvider(album.id).notifier);
    final list = state.isReloading ? null : state.value;
    final me = ref.watch(myProfileProvider).value?.username;
    final arrangement = ref.watch(textArrangementProvider(album.id));
    final arranger = ref.read(textArrangementProvider(album.id).notifier);
    VoidCallback? optionsOf(Description text) =>
        text.canChange || text.canDelete
        ? () => showTextOptionsSheet(context, album.id, text)
        : null;
    final Widget? body;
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
      body = null;
    }
    if (body != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, body],
          ),
        ),
      );
    }
    final loaded = list!;
    final texts = arrangement.arrange(loaded.items);
    final canArrange = album.canArrange && texts.length > 1;
    final enabled = !arrangement.isSaving;
    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 24),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                if (canArrange)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppSpacing.betweenFields,
                    ),
                    child: Text(
                      arrangeTextsHint,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          if (canArrange)
            SliverReorderableList(
              itemCount: texts.length,
              onReorderItem: arranger.move,
              itemBuilder: (context, index) => _ArrangeableText(
                key: ValueKey(texts[index].id),
                index: index,
                last: texts.length - 1,
                enabled: enabled,
                onMove: arranger.move,
                child: TextCard(
                  text: texts[index],
                  me: me,
                  onTap: optionsOf(texts[index]),
                ),
              ),
            )
          else
            SliverList.separated(
              itemCount: texts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) => TextCard(
                text: texts[index],
                me: me,
                onTap: optionsOf(texts[index]),
              ),
            ),
          if (loaded.hasMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: LoadMore(
                  hasMore: true,
                  isLoading: loaded.isLoadingMore,
                  failed: loaded.loadMoreFailed,
                  onLoadMore: viewModel.loadMore,
                  loadingLabel: 'Cargando más textos',
                  failedMessage: 'No pudimos cargar más textos.',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Como "Todavía no hay fotos." en la pestaña Fotos.
class _NoTexts extends StatelessWidget {
  const _NoTexts({required this.canWrite});

  final bool canWrite;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text('Todavía no hay textos sueltos.', style: style),
          if (canWrite) ...[
            const SizedBox(height: 4),
            Text(
              'Escribe el primero con «Escribir».',
              style: style,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.by);

  final int by;
}

/// Una tarjeta que se arrastra: mantenerla apretada en el teléfono o la
/// agarradera con el mouse (Pt5), Ctrl + ↑/↓ con el teclado, y las acciones
/// de mover que da la lista al lector de pantalla.
class _ArrangeableText extends StatelessWidget {
  const _ArrangeableText({
    super.key,
    required this.index,
    required this.last,
    required this.enabled,
    required this.onMove,
    required this.child,
  });

  final int index;
  final int last;
  final bool enabled;
  final void Function(int from, int to) onMove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FocusableActionDetector(
        enabled: enabled,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowUp, control: true):
              _MoveIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown, control: true):
              _MoveIntent(1),
        },
        actions: {
          _MoveIntent: CallbackAction<_MoveIntent>(
            onInvoke: (intent) {
              final to = index + intent.by;
              if (to >= 0 && to <= last) onMove(index, to);
              return null;
            },
          ),
        },
        // Como las fotos: con el dedo se mantiene apretada; con el mouse se
        // arrastra al momento desde cualquier parte de la tarjeta.
        child: _DragListener(
          index: index,
          enabled: enabled,
          child: Row(
            children: [
              Expanded(child: child),
              // Solo una señal: las acciones de mover ya las da la lista.
              const ExcludeSemantics(
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: SizedBox.square(
                    dimension: 44,
                    child: Icon(
                      Icons.drag_indicator,
                      color: AppColors.textSecondary,
                    ),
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

/// Empieza el arrastre según el puntero, con un solo reconocedor por toque:
/// el dedo o el lápiz mantienen apretado (para no confundirlo con el
/// scroll); el mouse arrastra al momento, y un clic sin mover sigue abriendo
/// las opciones del texto.
class _DragListener extends StatelessWidget {
  const _DragListener({
    required this.index,
    required this.enabled,
    required this.child,
  });

  final int index;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: enabled
          ? (event) =>
                SliverReorderableList.maybeOf(context)?.startItemDragReorder(
                  index: index,
                  event: event,
                  recognizer: mousePointerDevices.contains(event.kind)
                      ? ImmediateMultiDragGestureRecognizer(debugOwner: this)
                      : DelayedMultiDragGestureRecognizer(debugOwner: this),
                )
          : null,
      child: child,
    );
  }
}
