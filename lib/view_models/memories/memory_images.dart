import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/memories_repository.dart';

/// Las imágenes de un recuerdo para las vistas: solo ven un [ImageProvider],
/// nunca el repositorio ni `dio` (CLAUDE.md §7). Al cambiar de cuenta se
/// vacía el imageCache entero (main.dart, HU-08).
class MemoryImages {
  const MemoryImages(this._repository);

  final MemoriesRepository _repository;

  /// La miniatura de la primera página, para la tarjeta.
  ImageProvider cover(String albumId, String memoryId) =>
      _repository.thumbnail(albumId, memoryId, 1);

  /// Una página entera, para el visor. [position] desde 1.
  ImageProvider page(String albumId, String memoryId, int position) =>
      _repository.page(albumId, memoryId, position);
}

final memoryImagesProvider = Provider<MemoryImages>(
  (ref) => MemoryImages(ref.watch(memoriesRepositoryProvider)),
);
