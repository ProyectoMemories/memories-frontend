import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/album.dart';
import '../../repositories/photos_repository.dart';

/// Las imágenes de un álbum para las vistas: solo ven un [ImageProvider],
/// nunca el repositorio ni `dio` (CLAUDE.md §7, design.md §12.2).
class PhotoImages {
  const PhotoImages(this._repository);

  final PhotosRepository _repository;

  /// Miniatura para la cuadrícula.
  ImageProvider thumbnail(String albumId, String photoId) =>
      _repository.thumbnail(albumId, photoId);

  /// La foto completa, para "Foto".
  ImageProvider file(String albumId, String photoId) =>
      _repository.file(albumId, photoId);

  /// La portada del álbum, o null si no tiene: la miniatura de la foto
  /// elegida o la imagen subida (D98).
  ImageProvider? cover(Album album) => switch (album.cover) {
    null => null,
    AlbumCover(photoId: final photoId?) => thumbnail(album.id, photoId),
    AlbumCover() => _repository.cover(album.id),
  };
}

final photoImagesProvider = Provider<PhotoImages>(
  (ref) => PhotoImages(ref.watch(photosRepositoryProvider)),
);
