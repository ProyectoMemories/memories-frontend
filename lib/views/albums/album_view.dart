import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/album_notice.dart';
import '../../view_models/albums/album_view_model.dart';
import '../../view_models/albums/photo_arrangement_view_model.dart';
import '../../view_models/albums/text_arrangement_view_model.dart';
import '../app_router.dart';
import '../memories/album_memories_section.dart';
import '../memories/generate_memory_footer.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_segmented.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'album_actions.dart';
import 'album_header.dart';
import 'album_notice_listener.dart';
import 'album_options_sheet.dart';
import 'album_photos_section.dart';
import 'album_texts_section.dart';
import 'arrange_footer.dart';
import 'leave_arrange_sheet.dart';
import 'viewer_notice_card.dart';

/// Las dos pestañas del álbum (P1 de memories M1). "Calendario" llega en M3.
enum AlbumTab {
  content('Contenido'),
  memories('Recuerdos');

  const AlbumTab(this.label);

  final String label;
}

/// El álbum (HU-03, HU-18, design.md §4 y §12.4): el encabezado y, debajo,
/// su contenido o sus recuerdos.
class AlbumView extends ConsumerStatefulWidget {
  const AlbumView({
    super.key,
    required this.albumId,
    this.initialTab = AlbumTab.content,
  });

  final String albumId;

  /// "Volver al álbum" desde un recuerdo lo abre en Recuerdos. Cambiar de
  /// pestaña no cambia la ruta (P1).
  final AlbumTab initialTab;

  @override
  ConsumerState<AlbumView> createState() => _AlbumViewState();
}

class _AlbumViewState extends ConsumerState<AlbumView> {
  late AlbumTab _tab = widget.initialTab;

  String get albumId => widget.albumId;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  /// Con un orden sin guardar, pregunta antes. Sale en el cuadro siguiente:
  /// el PopScope tiene que ver primero que ya no hay cambios.
  Future<void> _leave(BuildContext context) async {
    if (!await confirmLeaveWithArrangement(context, ref, albumId)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) _back(context);
    });
  }

  /// Guardar u ordenar es de Contenido: con un orden sin guardar, ir a
  /// Recuerdos pide descartarlo antes (los recuerdos se ordenarán aparte).
  Future<void> _switchTab(BuildContext context, AlbumTab tab) async {
    if (tab == _tab) return;
    if (!await confirmLeaveWithArrangement(context, ref, albumId)) return;
    if (mounted) setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(albumProvider(albumId));
    // Al recargar (después de editar) se sigue viendo el de antes.
    final album = state.value;
    final canArrange = album?.canArrange ?? false;
    // Fotos o textos movidos: un solo pie para los dos (Pt6 de A5b).
    final dirty =
        canArrange &&
        (ref.watch(photoArrangementProvider(albumId)).isDirty ||
            ref.watch(textArrangementProvider(albumId)).isDirty);
    final Widget body;
    if (album != null) {
      body = _AlbumContent(
        album,
        tab: _tab,
        onTab: (tab) => _switchTab(context, tab),
      );
    } else if (state.isLoading) {
      body = const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Cargando el álbum'),
      );
    } else if (state.hasError) {
      body = MaxWidthBox(
        child: RetryMessage(
          message: 'No pudimos cargar el álbum.',
          onRetry: ref.read(albumProvider(albumId).notifier).reload,
        ),
      );
    } else {
      body = const MaxWidthBox(child: _Unavailable());
    }
    return AlbumNoticeListener(
      place: AlbumNoticePlace.album,
      child: PopScope(
        canPop: !dirty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave(context);
        },
        child: Scaffold(
          // Abajo del todo: los avisos salen encima, sin taparlo. El pie de
          // ordenar es solo de Contenido.
          bottomNavigationBar: canArrange && _tab == AlbumTab.content
              ? ArrangeFooter(albumId: albumId)
              : _tab == AlbumTab.memories && (album?.canGenerate ?? false)
              ? GenerateMemoryFooter(albumId: albumId)
              : null,
          body: SafeArea(
            // La lista ocupa todo el ancho (su barra va al borde en PC); la
            // barra de arriba y los avisos van centrados.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MaxWidthBox(
                  child: AuthTopBar(
                    title: '',
                    onBack: () => _leave(context),
                    // Miembros los ve todo el que tiene acceso (RN-78, P1 de
                    // A3b); las opciones son solo del dueño (RN-05).
                    actions: [
                      if (album != null)
                        (
                          icon: Icons.group_outlined,
                          tooltip: 'Miembros del álbum',
                          onPressed: () =>
                              context.push(AppRoutes.albumMembers(album.id)),
                        ),
                      if (album != null && album.isOwner)
                        (
                          icon: Icons.more_horiz,
                          tooltip: 'Más opciones del álbum',
                          onPressed: () =>
                              showAlbumOptionsSheet(context, album),
                        ),
                    ],
                  ),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AlbumContent extends StatelessWidget {
  const _AlbumContent(this.album, {required this.tab, required this.onTab});

  final Album album;
  final AlbumTab tab;
  final ValueChanged<AlbumTab> onTab;

  @override
  Widget build(BuildContext context) {
    return CenteredScrollArea(
      builder: (context, side, _) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20 + side, 0, 20 + side, 24),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: AlbumHeader(
                    album: album,
                    action: album.canUpload || album.canWrite
                        ? AlbumActions(album: album)
                        : null,
                  ),
                ),
                if (album.role == AlbumRole.viewer)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: ViewerNoticeCard(),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 20),
                    child: AppSegmented<AlbumTab>(
                      values: AlbumTab.values,
                      selected: tab,
                      labelOf: (tab) => tab.label,
                      onSelected: onTab,
                    ),
                  ),
                ),
                if (tab == AlbumTab.memories)
                  AlbumMemoriesSection(album: album)
                else ...[
                  // P1 de A5: antes que las fotos, que crecen con "Cargar más".
                  AlbumTextsSection(album: album),
                  AlbumPhotosSection(album: album),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// No existe o ya no tengo acceso: no se dice cuál de las dos (D60).
class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Este álbum ya no está disponible.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Volver a Inicio',
            onPressed: () => context.go(AppRoutes.home),
          ),
        ],
      ),
    );
  }
}
