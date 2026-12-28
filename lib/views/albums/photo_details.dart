import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/album.dart';
import '../../repositories/photo.dart';
import '../../view_models/albums/album_cover_view_model.dart';
import '../../view_models/albums/album_notice.dart';
import '../../view_models/albums/download_photo_view_model.dart';
import '../../view_models/albums/photo_rules.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_toast.dart';
import 'photo_date_text.dart';
import 'photo_place_card.dart';
import 'photo_text_actions.dart';
import 'photo_text_quote.dart';

/// Debajo de la foto (HU-18, HU-22, HU-33, HU-42, V4Foto): la fecha, quién
/// la subió, su texto, el lugar, "Descargar" para todos y, según el rol,
/// los botones del texto, "Editar", "Borrar" y "Usar como portada".
class PhotoDetails extends ConsumerWidget {
  const PhotoDetails({
    super.key,
    required this.album,
    required this.photo,
    required this.onEdit,
    required this.onDelete,
  });

  final Album album;
  final Photo photo;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _uploadedBy(String? me) => switch (photo.uploadedBy) {
    null => 'Subida por una cuenta eliminada',
    final owner when owner.username == me => 'Subida por ti',
    final owner => 'Subida por ${owner.fullName}',
  };

  Future<void> _useAsCover(BuildContext context, WidgetRef ref) async {
    final viewModel = ref.read(albumCoverProvider(album.id).notifier);
    final done = await viewModel.choose(
      photo.id,
      place: AlbumNoticePlace.photo,
    );
    final error = ref.read(albumCoverProvider(album.id)).errorMessage;
    if (!done && error != null && context.mounted) {
      showAppToast(context, error);
    }
  }

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final args = (albumId: album.id, photoId: photo.id);
    final error = await ref
        .read(downloadPhotoProvider(args).notifier)
        .download(photo);
    if (error != null && context.mounted) showAppToast(context, error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloading = ref.watch(
      downloadPhotoProvider((albumId: album.id, photoId: photo.id)),
    );
    final textTheme = Theme.of(context).textTheme;
    final me = ref.watch(myProfileProvider).value?.username;
    final coverBusy = ref.watch(albumCoverProvider(album.id)).isSending;
    final isCover = album.cover?.photoId == photo.id;
    final canChange = canChangePhoto(album, photo, me);
    final location = photo.location;
    final text = photo.description;
    // P3: "Editar" y "Borrar" juntos; "Usar como portada" debajo.
    // Los del texto en su propia fila (A5, P5), así "Editar" y "Borrar"
    // siguen juntos.
    final textButtons = photoTextButtons(context, album, photo, me);
    final buttons = [
      if (canChange)
        SecondaryButton(
          label: 'Editar',
          icon: Icons.edit_outlined,
          onPressed: onEdit,
        ),
      if (canChange)
        SecondaryButton(
          label: 'Borrar',
          icon: Icons.delete_outline,
          isDanger: true,
          onPressed: onDelete,
        ),
      if (album.isOwner)
        SecondaryButton(
          label: isCover ? 'Es la portada' : 'Usar como portada',
          icon: isCover ? Icons.check : Icons.image_outlined,
          onPressed: isCover || coverBusy
              ? null
              : () => _useAsCover(context, ref),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: photoDateText(photo.takenOn),
          excludeSemantics: true,
          child: Text(
            photoDateLabel(photo.takenOn),
            style: textTheme.labelMedium,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _uploadedBy(me),
          style: textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        if (text != null) ...[
          const SizedBox(height: 16),
          PhotoTextQuote(text: text, me: me),
        ],
        if (location != null) ...[
          const SizedBox(height: 16),
          PhotoPlaceCard(location: location, mapHeight: 120),
        ],
        const SizedBox(height: 16),
        // §17.5: "Descargar" para todos, solo y a todo el ancho.
        SecondaryButton(
          label: 'Descargar',
          icon: Icons.download_outlined,
          isLoading: downloading,
          onPressed: () => _download(context, ref),
        ),
        if (textButtons.isNotEmpty) ...[
          const SizedBox(height: 8),
          _ButtonRows(textButtons),
        ],
        if (buttons.isNotEmpty) ...[
          const SizedBox(height: 8),
          _ButtonRows(buttons),
        ],
      ],
    );
  }
}

/// De a dos por fila; si sobra uno, va solo a todo el ancho.
class _ButtonRows extends StatelessWidget {
  const _ButtonRows(this.buttons);

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var start = 0; start < buttons.length; start += 2) ...[
          if (start > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (final (index, button)
                  in buttons.skip(start).take(2).indexed) ...[
                if (index > 0) const SizedBox(width: 8),
                Expanded(child: button),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
