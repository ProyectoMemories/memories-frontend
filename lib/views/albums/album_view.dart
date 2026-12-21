import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/album_notice.dart';
import '../../view_models/albums/album_view_model.dart';
import '../../view_models/albums/photo_arrangement_view_model.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'album_header.dart';
import 'album_notice_listener.dart';
import 'album_options_sheet.dart';
import 'album_photos_section.dart';
import 'arrange_footer.dart';
import 'leave_arrange_sheet.dart';
import 'viewer_notice_card.dart';

/// El álbum (HU-03, HU-18, design.md §4 y §12.4): el encabezado y, debajo,
/// sus fotos.
class AlbumView extends ConsumerWidget {
  const AlbumView({super.key, required this.albumId});

  final String albumId;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  /// Con un orden sin guardar, pregunta antes. Sale en el cuadro siguiente:
  /// el PopScope tiene que ver primero que ya no hay cambios.
  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    if (!await confirmLeaveWithArrangement(context, ref, albumId)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) _back(context);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumProvider(albumId));
    // Al recargar (después de editar) se sigue viendo el de antes.
    final album = state.value;
    final canArrange = album?.canArrange ?? false;
    final dirty =
        canArrange && ref.watch(photoArrangementProvider(albumId)).isDirty;
    final Widget body;
    if (album != null) {
      body = _AlbumContent(album);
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
          if (!didPop) _leave(context, ref);
        },
        child: Scaffold(
          // Abajo del todo: los avisos salen encima, sin taparlo.
          bottomNavigationBar: canArrange
              ? ArrangeFooter(albumId: albumId)
              : null,
          body: SafeArea(
            // La lista ocupa todo el ancho (su barra va al borde en PC); la
            // barra de arriba y los avisos van centrados.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MaxWidthBox(
                  child: _TopBar(
                    onBack: () => _leave(context, ref),
                    // Miembros los ve todo el que tiene acceso (RN-78, P1 de
                    // A3b); las opciones son solo del dueño (RN-05).
                    onMembers: album == null
                        ? null
                        : () => context.push(AppRoutes.albumMembers(album.id)),
                    onOptions: album != null && album.isOwner
                        ? () => showAlbumOptionsSheet(context, album)
                        : null,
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onBack,
    required this.onMembers,
    required this.onOptions,
  });

  final VoidCallback onBack;
  final VoidCallback? onMembers;
  final VoidCallback? onOptions;

  static const _button = BoxConstraints.tightFor(width: 46, height: 46);

  @override
  Widget build(BuildContext context) {
    final onMembers = this.onMembers;
    final onOptions = this.onOptions;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Volver',
            constraints: _button,
            icon: const Icon(Icons.chevron_left, color: AppColors.textPrimary),
            onPressed: onBack,
          ),
          const Spacer(),
          if (onMembers != null)
            IconButton(
              tooltip: 'Miembros del álbum',
              constraints: _button,
              icon: const Icon(
                Icons.group_outlined,
                color: AppColors.textPrimary,
              ),
              onPressed: onMembers,
            ),
          if (onOptions != null)
            IconButton(
              tooltip: 'Más opciones del álbum',
              constraints: _button,
              icon: const Icon(Icons.more_horiz, color: AppColors.textPrimary),
              onPressed: onOptions,
            ),
        ],
      ),
    );
  }
}

class _AlbumContent extends StatelessWidget {
  const _AlbumContent(this.album);

  final Album album;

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
                    action: album.canUpload
                        ? SecondaryButton(
                            label: 'Subir fotos',
                            icon: Icons.upload,
                            onPressed: () =>
                                context.push(AppRoutes.uploadPhotos(album.id)),
                          )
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
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                AlbumPhotosSection(album: album),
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
