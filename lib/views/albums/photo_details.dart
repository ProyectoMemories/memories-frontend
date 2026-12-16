import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/album.dart';
import '../../repositories/photo.dart';
import '../../view_models/albums/album_cover_view_model.dart';
import '../../view_models/albums/album_notice.dart';
import '../../view_models/albums/photo_rules.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_toast.dart';
import 'photo_date_text.dart';

/// Debajo de la foto (HU-18, V4Foto): la fecha, quién la subió y, según el
/// rol, "Usar como portada" y "Borrar".
class PhotoDetails extends ConsumerWidget {
  const PhotoDetails({
    super.key,
    required this.album,
    required this.photo,
    required this.onDelete,
  });

  final Album album;
  final Photo photo;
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final me = ref.watch(myProfileProvider).value?.username;
    final coverBusy = ref.watch(albumCoverProvider(album.id)).isSending;
    final isCover = album.cover?.photoId == photo.id;
    final buttons = [
      if (album.isOwner)
        SecondaryButton(
          label: isCover ? 'Es la portada' : 'Usar como portada',
          icon: isCover ? Icons.check : Icons.image_outlined,
          onPressed: isCover || coverBusy
              ? null
              : () => _useAsCover(context, ref),
        ),
      if (canDeletePhoto(album, photo, me))
        SecondaryButton(
          label: 'Borrar',
          icon: Icons.delete_outline,
          isDanger: true,
          onPressed: onDelete,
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
        if (buttons.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (index, button) in buttons.indexed) ...[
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
