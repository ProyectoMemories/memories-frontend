import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'photo.dart';
import 'photo_files.dart' if (dart.library.js_interop) 'photo_files_web.dart';
import 'photo_shrink.dart' if (dart.library.js_interop) 'photo_shrink_web.dart';
import 'photo_taken_date.dart';
import 'photo_type.dart';

/// Lo que la persona eligió: las fotos que se pueden subir y el nombre de
/// los archivos que no son JPEG, PNG ni WebP (RN-37), que no se agregan.
class PhotoPick {
  const PhotoPick(this.photos, [this.rejected = const []]);

  final List<PickedPhoto> photos;
  final List<String> rejected;

  bool get isEmpty => photos.isEmpty && rejected.isEmpty;
}

/// Elige imágenes en la galería (Android) o en el disco (web) y las deja
/// listas para subir, con la fecha de toma si la traen (HU-25), sin tipos de
/// `image_picker` fuera de aquí (design.md §12.2 y §15.1). En los tests se
/// reemplaza por un doble.
///
/// En web el selector muestra solo JPEG, PNG y WebP (photo_files_web.dart);
/// como el diálogo igual deja elegir "Todos los archivos", en las dos
/// plataformas se revisan los bytes antes de agregar nada.
class PhotoPicker {
  PhotoPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  /// Cuántas fotos se suben por vez (HU-17).
  static const maxPerBatch = 20;

  // A4a P2: una foto de 12 MP queda en 1 a 3 MB, bajo el tope de 5 MB
  // (RN-38), y se ve bien en una pantalla 4K. En web llega el original y lo
  // achica shrinkPhoto, para no perder la fecha (A4d P2).
  static const double _maxSide = 3840;
  static const int _quality = 90;

  final ImagePicker _picker;

  /// Varias fotos para subir al álbum; vacía si la persona cancela.
  Future<PhotoPick> pickMany({int limit = maxPerBatch}) async {
    if (kIsWeb) return _check(await pickPhotoFiles(multiple: true));
    final files = await _picker.pickMultiImage(
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
      limit: limit,
      // La fecha se lee de los bytes (D101): no hace falta pedir más permisos.
      requestFullMetadata: false,
    );
    return _check(await _read(files));
  }

  /// Una imagen para la portada; vacía si la persona cancela.
  Future<PhotoPick> pickOne() async {
    if (kIsWeb) return _check(await pickPhotoFiles(multiple: false));
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
      requestFullMetadata: false,
    );
    return _check(await _read([?file]));
  }

  static Future<List<({String name, Uint8List bytes})>> _read(
    List<XFile> files,
  ) async => [
    for (final file in files)
      (name: file.name, bytes: await file.readAsBytes()),
  ];

  // De a una: en web cada original puede pesar 20 MB.
  static Future<PhotoPick> _check(
    List<({String name, Uint8List bytes})> files,
  ) async {
    final photos = <PickedPhoto>[];
    final rejected = <String>[];
    for (final file in files) {
      if (supportedPhotoType(file.bytes) == null) {
        rejected.add(file.name);
        continue;
      }
      photos.add(
        PickedPhoto(
          name: file.name,
          bytes: await shrinkPhoto(file.bytes),
          takenOn: photoTakenDate(file.bytes),
        ),
      );
    }
    return PhotoPick(photos, rejected);
  }
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());
