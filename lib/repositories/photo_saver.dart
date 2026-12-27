import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'photo_saver_android.dart'
    if (dart.library.js_interop) 'photo_saver_web.dart'
    as platform;

/// Por qué no se pudo guardar una foto en el teléfono (solo Android).
enum PhotoSaveProblem {
  /// El sistema no dio permiso (Android 10 o anterior).
  denied,

  /// No hay espacio libre.
  noSpace,
}

/// No se pudo guardar la foto en el teléfono por [problem].
class PhotoSaveError implements Exception {
  const PhotoSaveError(this.problem);

  final PhotoSaveProblem problem;
}

/// Guarda una foto descargada (A4c, D105 (3), design §17.2): en Android, en la
/// galería, álbum "Memories"; en web, como una descarga del navegador.
class PhotoSaver {
  const PhotoSaver();

  /// En Android la foto queda en la galería del teléfono; en web, donde el
  /// navegador guarda las descargas.
  bool get savesToGallery => !kIsWeb;

  /// Guarda [bytes] como [fileName] (con extensión). Lanza [PhotoSaveError]
  /// si el teléfono no la deja guardar.
  Future<void> save(Uint8List bytes, String fileName, String? contentType) =>
      platform.savePhoto(bytes, fileName, contentType);
}

final photoSaverProvider = Provider<PhotoSaver>((ref) => const PhotoSaver());
