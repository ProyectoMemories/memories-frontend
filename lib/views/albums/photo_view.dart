import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/album.dart';
import '../../repositories/photo.dart';
import '../../view_models/albums/album_notice.dart';
import '../../view_models/albums/album_photos_view_model.dart';
import '../../view_models/albums/album_view_model.dart';
import '../../view_models/albums/photo_images.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'album_notice_listener.dart';
import 'delete_photo_sheet.dart';
import 'edit_photo_sheet.dart';
import 'photo_details.dart';

/// "Foto" (HU-18, V4Foto, design.md §12.4): la foto completa sobre fondo
/// oscuro, se pasa a la anterior o la siguiente deslizando (en PC también
/// con flechas y el teclado), y debajo la fecha y las acciones.
class PhotoView extends ConsumerStatefulWidget {
  const PhotoView({super.key, required this.albumId, required this.photoId});

  final String albumId;
  final String photoId;

  @override
  ConsumerState<PhotoView> createState() => _PhotoViewState();
}

class _PhotoViewState extends ConsumerState<PhotoView> {
  /// La foto que se ve; cambia al deslizar.
  late String _currentId = widget.photoId;
  PageController? _pages;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  void _back() => context.canPop()
      ? context.pop()
      : context.go(AppRoutes.album(widget.albumId));

  void _onPageChanged(PhotoList list, int index) {
    setState(() => _currentId = list.items[index].id);
    // P6: al llegar a la última se piden más, sin contador.
    if (index == list.items.length - 1 && list.hasMore) {
      ref.read(albumPhotosProvider(widget.albumId).notifier).loadMore();
    }
  }

  void _go(int step) {
    // Sin la foto en pantalla (por ejemplo, recién borrada) no hay a dónde ir.
    final pages = _pages;
    if (pages == null || !pages.hasClients) return;
    pages.animateToPage(
      (pages.page?.round() ?? 0) + step,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  /// La lista puede cambiar con la pantalla abierta (termina una subida más
  /// nueva, se borra otra foto): la página vuelve a la foto que se veía,
  /// para que la imagen, sus datos y "Borrar" sean de la misma.
  void _keepPage(PageController pages, int index) {
    if (!pages.hasClients || pages.page?.round() == index) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && pages.hasClients) pages.jumpToPage(index);
    });
  }

  Future<void> _delete(Album album, Photo photo) async {
    final deleted = await showDeletePhotoSheet(
      context,
      album: album,
      photo: photo,
    );
    if (deleted && mounted) _back();
  }

  @override
  Widget build(BuildContext context) {
    final albumState = ref.watch(albumProvider(widget.albumId));
    final album = albumState.value;
    final photosState = ref.watch(albumPhotosProvider(widget.albumId));
    final list = photosState.value;
    // La foto y sus datos ocupan todo el ancho (su barra va al borde en
    // PC); los demás estados van centrados.
    Widget centered(Widget child) =>
        MaxWidthBox(alignment: Alignment.topCenter, child: child);
    final Widget body;
    if (albumState.hasValue && album == null) {
      // 404 del álbum (D60): no se dice si existe.
      body = centered(
        _Gone(text: 'Este álbum ya no está disponible.', onBack: _back),
      );
    } else if (photosState.hasError && list == null) {
      body = centered(
        RetryMessage(
          message: 'No pudimos cargar la foto.',
          onRetry: ref
              .read(albumPhotosProvider(widget.albumId).notifier)
              .reload,
        ),
      );
    } else if (album == null || list == null) {
      body = const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Cargando la foto'),
      );
    } else {
      final index = list.items.indexWhere((photo) => photo.id == _currentId);
      body = index < 0
          ? centered(_Gone(text: photoGoneNotice, onBack: _back))
          : _content(album, list, index);
    }
    return AlbumNoticeListener(
      place: AlbumNoticePlace.photo,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(-1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(1),
          const SingleActivator(LogicalKeyboardKey.escape): _back,
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            body: SafeArea(
              // "Volver" va fijo arriba, fuera de la foto (dentro se confundía
              // con la flecha de la foto anterior) y también mientras carga.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MaxWidthBox(
                    child: AuthTopBar(title: album?.name ?? '', onBack: _back),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(Album album, PhotoList list, int index) {
    final pages = _pages ??= PageController(initialPage: index);
    _keepPage(pages, index);
    final photo = list.items[index];
    final height = math.min(MediaQuery.sizeOf(context).height * .55, 480.0);
    return CenteredScrollArea(
      builder: (context, side, width) {
        final wide = width >= 600;
        return ListView(
          children: [
            Padding(
              // Con bordes redondos, en el celular y en PC.
              padding: EdgeInsets.fromLTRB(20 + side, 0, 20 + side, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ColoredBox(
                          color: AppColors.textPrimary,
                          child: PageView.builder(
                            controller: pages,
                            itemCount: list.items.length,
                            onPageChanged: (page) => _onPageChanged(list, page),
                            itemBuilder: (context, page) =>
                                _ZoomablePhoto(album.id, list.items[page]),
                          ),
                        ),
                      ),
                      if (wide && index > 0)
                        _SideArrow(left: true, onPressed: () => _go(-1)),
                      if (wide && index < list.items.length - 1)
                        _SideArrow(left: false, onPressed: () => _go(1)),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20 + side, 16, 20 + side, 24),
              child: PhotoDetails(
                album: album,
                photo: photo,
                onEdit: () => showEditPhotoSheet(
                  context,
                  albumId: album.id,
                  photo: photo,
                ),
                onDelete: () => _delete(album, photo),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// La foto completa, sin recortar; se acerca con dos dedos o la rueda.
class _ZoomablePhoto extends ConsumerWidget {
  const _ZoomablePhoto(this.albumId, this.photo);

  final String albumId;
  final Photo photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InteractiveViewer(
      maxScale: 4,
      child: Image(
        image: ref.watch(photoImagesProvider).file(albumId, photo.id),
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: 'La foto',
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : const Center(
                child: CircularProgressIndicator(
                  color: AppColors.surface,
                  semanticsLabel: 'Cargando la foto',
                ),
              ),
        errorBuilder: (_, _, _) => const Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: AppColors.surface,
            size: 32,
          ),
        ),
      ),
    );
  }
}

/// Botón redondo de 46 px sobre la foto, con fondo `surface` al 92 %.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: .92),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints.tightFor(width: 46, height: 46),
        icon: Icon(icon, color: AppColors.textPrimary),
        onPressed: onPressed,
      ),
    );
  }
}

class _SideArrow extends StatelessWidget {
  const _SideArrow({required this.left, required this.onPressed});

  final bool left;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left ? 12 : null,
      right: left ? null : 12,
      top: 0,
      bottom: 0,
      child: Center(
        child: _RoundButton(
          icon: left ? Icons.chevron_left : Icons.chevron_right,
          tooltip: left ? 'Foto anterior' : 'Foto siguiente',
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// La foto ya no está (la borraron, o el enlace no es de este álbum), o el
/// álbum ya no está disponible.
class _Gone extends StatelessWidget {
  const _Gone({required this.text, required this.onBack});

  final String text;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Volver al álbum', onPressed: onBack),
        ],
      ),
    );
  }
}
