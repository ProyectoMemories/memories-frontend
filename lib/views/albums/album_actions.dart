import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/album.dart';
import '../app_router.dart';
import '../widgets/app_buttons.dart';

/// "Subir fotos" y "Escribir" lado a lado (HU-17, HU-40, V4TextoGuardado).
/// Solo para dueño y editores: decide la API.
class AlbumActions extends StatelessWidget {
  const AlbumActions({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SecondaryButton(
            label: 'Subir fotos',
            icon: Icons.upload,
            onPressed: () => context.push(AppRoutes.uploadPhotos(album.id)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SecondaryButton(
            label: 'Escribir',
            icon: Icons.notes,
            onPressed: () => context.push(AppRoutes.newText(album.id)),
          ),
        ),
      ],
    );
  }
}
