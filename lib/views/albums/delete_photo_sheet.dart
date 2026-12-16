import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/album.dart';
import '../../repositories/photo.dart';
import '../../view_models/albums/delete_photo_view_model.dart';
import '../../view_models/albums/photo_images.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/form_error_text.dart';
import '../widgets/sheet_points.dart';

/// "¿Borrar esta foto del álbum?" (HU-19, V4BorrarFoto). true si se borró.
Future<bool> showDeletePhotoSheet(
  BuildContext context, {
  required Album album,
  required Photo photo,
}) async =>
    await showAppSheet<bool>(
      context,
      canDragToClose: false,
      builder: (_) => DeletePhotoSheet(album: album, photo: photo),
    ) ??
    false;

class DeletePhotoSheet extends ConsumerWidget {
  const DeletePhotoSheet({super.key, required this.album, required this.photo});

  final Album album;
  final Photo photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deletePhotoProvider);
    final busy = state.isSending;
    final isCover = album.cover?.photoId == photo.id;
    Future<void> delete() async {
      final navigator = Navigator.of(context);
      final deleted = await ref
          .read(deletePhotoProvider.notifier)
          .delete(album, photo);
      if (deleted) navigator.pop(true);
    }

    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox.square(
                  dimension: 64,
                  child: ColoredBox(
                    color: AppColors.iconTile,
                    child: Image(
                      image: ref
                          .watch(photoImagesProvider)
                          .thumbnail(album.id, photo.id),
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    '¿Borrar esta foto del álbum?',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SheetPoints([
            const TextSpan(text: 'Los recuerdos que ya la usan no cambian.'),
            if (isCover)
              const TextSpan(
                text: 'Es la portada: el álbum quedará sin portada.',
              ),
            const TextSpan(text: 'No se puede deshacer.'),
          ]),
          FormMessage(state.errorMessage),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Borrar foto',
            icon: Icons.delete_outline,
            onPressed: delete,
            isLoading: busy,
            isDanger: true,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Cancelar',
            onPressed: busy ? null : () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
