import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/album.dart';
import '../../view_models/albums/album_cover_view_model.dart';
import '../../view_models/albums/album_view_model.dart';
import '../../view_models/albums/photo_images.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';
import '../widgets/app_sheet.dart';
import '../widgets/form_error_text.dart';
import '../widgets/option_row.dart';
import 'album_card.dart' show albumCoverColor;

/// "Portada" (HU-20, P4): la de ahora y elegir, subir o quitar. Solo el
/// dueño llega aquí. El aviso del cambio sale en el álbum.
Future<void> showAlbumCoverSheet(BuildContext context, String albumId) async {
  final choose = await showAppSheet<bool>(
    context,
    canDragToClose: false,
    builder: (_) => AlbumCoverSheet(albumId: albumId),
  );
  if (choose == true && context.mounted) {
    await context.push(AppRoutes.chooseCover(albumId));
  }
}

class AlbumCoverSheet extends ConsumerStatefulWidget {
  const AlbumCoverSheet({super.key, required this.albumId});

  final String albumId;

  @override
  ConsumerState<AlbumCoverSheet> createState() => _AlbumCoverSheetState();
}

enum _Action { upload, remove }

class _AlbumCoverSheetState extends ConsumerState<AlbumCoverSheet> {
  /// La fila que espera, para mostrar su indicador.
  _Action? _running;

  Future<void> _run(_Action action) async {
    final viewModel = ref.read(albumCoverProvider(widget.albumId).notifier);
    final navigator = Navigator.of(context);
    setState(() => _running = action);
    final done = await switch (action) {
      _Action.upload => viewModel.upload(),
      _Action.remove => viewModel.remove(),
    };
    if (!mounted) return;
    if (done) {
      navigator.pop(false);
    } else {
      setState(() => _running = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    // El álbum de ahora: cambia si la portada cambió.
    final album = ref.watch(albumProvider(widget.albumId)).value;
    final state = ref.watch(albumCoverProvider(widget.albumId));
    final busy = _running != null || state.isSending;
    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Portada',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 14),
          if (album != null) _CurrentCover(album),
          const SizedBox(height: 8),
          OptionRow(
            icon: Icons.photo_library_outlined,
            label: 'Elegir una foto del álbum',
            onTap: busy ? null : () => Navigator.of(context).pop(true),
          ),
          const Divider(height: 1, indent: 52),
          OptionRow(
            icon: Icons.upload,
            label: 'Subir una imagen',
            subtitle: 'No se suma a las fotos del álbum',
            isLoading: _running == _Action.upload,
            loadingLabel: 'Subiendo la portada',
            onTap: busy ? null : () => _run(_Action.upload),
          ),
          if (album?.cover != null) ...[
            const Divider(height: 1, indent: 52),
            OptionRow(
              icon: Icons.hide_image_outlined,
              label: 'Quitar portada',
              isDanger: true,
              isLoading: _running == _Action.remove,
              loadingLabel: 'Quitando la portada',
              onTap: busy ? null : () => _run(_Action.remove),
            ),
          ],
          FormMessage(state.errorMessage),
        ],
      ),
    );
  }
}

/// La portada de ahora (V4EditarAlbum): miniatura de 52 px o el color del
/// álbum con "Sin portada".
class _CurrentCover extends ConsumerWidget {
  const _CurrentCover(this.album);

  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(photoImagesProvider).cover(album);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox.square(
              dimension: 52,
              child: ColoredBox(
                color: albumCoverColor(album.category),
                child: image == null
                    ? null
                    : Image(
                        image: image,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              image == null ? 'Sin portada' : 'Portada actual',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
