import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/photo.dart';
import '../../view_models/albums/album_photos_view_model.dart';
import '../../view_models/albums/album_texts_view_model.dart';
import '../../view_models/albums/write_text_view_model.dart';
import '../app_router.dart';
import 'write_text_view.dart';

/// Corregir un texto suelto (`/albums/:id/texts/:textId/edit`): lo toma de
/// la lista del álbum. Si no está (se recargó la página en la web), vuelve
/// al álbum: no hay un endpoint para pedir un solo texto (design.md §18.8).
class EditTextRoute extends ConsumerWidget {
  const EditTextRoute({super.key, required this.albumId, required this.textId});

  final String albumId;
  final String textId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumTextsProvider(albumId));
    if (state.isLoading && !state.hasValue) return const _Loading();
    final text = state.value?.items.where((item) => item.id == textId);
    if (text == null || text.isEmpty) {
      return _GoBack(AppRoutes.album(albumId));
    }
    return WriteTextView(target: EditStandaloneText(albumId, text.first));
  }
}

/// El texto de una foto (`/albums/:id/photos/:photoId/text`): toma la foto
/// de la lista del álbum; si no está, vuelve a "Foto", que lo explica.
class PhotoTextRoute extends ConsumerWidget {
  const PhotoTextRoute({
    super.key,
    required this.albumId,
    required this.photoId,
  });

  final String albumId;
  final String photoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumPhotosProvider(albumId));
    if (state.isLoading && !state.hasValue) return const _Loading();
    final Iterable<Photo>? photo = state.value?.items.where(
      (item) => item.id == photoId,
    );
    if (photo == null || photo.isEmpty) {
      return _GoBack(AppRoutes.albumPhoto(albumId, photoId));
    }
    return WriteTextView(target: TextOnPhoto(albumId, photo.first));
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: CircularProgressIndicator(semanticsLabel: 'Cargando el texto'),
    ),
  );
}

/// Vuelve a [route] después de este frame (no se navega mientras se arma).
class _GoBack extends StatelessWidget {
  const _GoBack(this.route);

  final String route;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go(route);
    });
    return const _Loading();
  }
}
