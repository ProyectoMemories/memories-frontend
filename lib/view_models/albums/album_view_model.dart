import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/api_error.dart';

/// El álbum abierto (HU-03, design.md §3).
///
/// `null` es "no disponible": no existe o ya no tengo acceso (404, D60). Un
/// fallo de conexión queda como `AsyncError` y se reintenta con [reload].
class AlbumViewModel extends AsyncNotifier<Album?> {
  AlbumViewModel(this._id);

  final String _id;

  @override
  Future<Album?> build() async {
    try {
      return await ref.read(albumsRepositoryProvider).album(_id);
    } on ApiError catch (error) {
      if (error.code == ApiErrorCode.notFound) return null;
      rethrow;
    }
  }

  void reload() => ref.invalidateSelf();

  /// Cambia solo las etiquetas del álbum ya cargado, sin volver a pedirlo
  /// (design.md §8.2).
  void setTags(List<AlbumTag> tags) {
    final album = state.value;
    if (album != null) state = AsyncData(album.withTags(tags));
  }

  void removeTag(String name) {
    final album = state.value;
    if (album == null) return;
    setTags([
      for (final tag in album.tags)
        if (tag.name != name) tag,
    ]);
  }
}

final albumProvider = AsyncNotifierProvider.autoDispose
    .family<AlbumViewModel, Album?, String>(
      AlbumViewModel.new,
      // Sin reintentos solos: "Reintentar" lo decide la persona.
      retry: (_, _) => null,
    );
