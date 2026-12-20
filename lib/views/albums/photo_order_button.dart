import 'package:flutter/material.dart';

import '../../repositories/album.dart';
import '../../view_models/albums/photo_rules.dart';
import '../theme/app_colors.dart';
import 'photo_order_sheet.dart';

/// El orden de las fotos, a la derecha de "FOTOS" (HU-29, P1). Quien puede
/// cambiarlo o ordenar a mano lo toca y sale la hoja; los demás solo lo
/// leen.
class PhotoOrderButton extends StatelessWidget {
  const PhotoOrderButton({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final text = album.photoOrder.shortLabel;
    final spoken = 'Orden: ${text.toLowerCase()}';
    if (!album.isOwner && !canArrange(album)) {
      return Semantics(
        label: spoken,
        excludeSemantics: true,
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.textSecondary),
        ),
      );
    }
    return TextButton.icon(
      onPressed: () => showPhotoOrderSheet(context, album),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.expand_more, size: 18),
      label: Text(text, semanticsLabel: spoken),
    );
  }
}
