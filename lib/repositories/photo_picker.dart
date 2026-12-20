import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'photo.dart';
import 'photo_files.dart' if (dart.library.js_interop) 'photo_files_web.dart';
import 'photo_shrink.dart' if (dart.library.js_interop) 'photo_shrink_web.dart';
import 'photo_taken_date.dart';
import 'photo_type.dart';

/// Lo que la persona eligió: las fotos que se pueden subir y el nombre de
/// los archivos que no son JPEG, PNG ni WebP (RN-37) o que no se pudieron
/// leer, que no se agregan.
class PhotoPick {
  const PhotoPick(
    this.photos, [
    this.rejected = const [],
    this.tooMany = false,
  ]);

  final List<PickedPhoto> photos;
  final List<String> rejected;

  /// Se eligieron más que el límite: las de más no se leyeron.
  final bool tooMany;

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
    // En web el selector no tiene límite: se corta antes de leer.
    if (kIsWeb) return _check(await pickPhotoFiles(multiple: true), limit);
    final files = await _picker.pickMultiImage(
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
      limit: limit,
      // La fecha se lee de los bytes (D101): no hace falta pedir más permisos.
      requestFullMetadata: false,
    );
    return _check(_lazy(files), limit);
  }

  /// Una imagen para la portada; vacía si la persona cancela.
  Future<PhotoPick> pickOne() async {
    if (kIsWeb) return _check(await pickPhotoFiles(multiple: false), 1);
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
      requestFullMetadata: false,
    );
    return _check(_lazy([?file]), 1);
  }

  static List<PhotoFile> _lazy(List<XFile> files) => [
    for (final file in files) (name: file.name, read: file.readAsBytes),
  ];

  // De a una: en web cada original puede pesar 20 MB, y se suelta apenas
  // se achica.
  static Future<PhotoPick> _check(List<PhotoFile> files, int limit) async {
    final photos = <PickedPhoto>[];
    final rejected = <String>[];
    for (final file in files.take(limit)) {
      final photo = await _photo(file);
      photo == null ? rejected.add(file.name) : photos.add(photo);
    }
    return PhotoPick(photos, rejected, files.length > limit);
  }

  /// Null si no es JPEG, PNG ni WebP, o si no se pudo leer (por ejemplo, se
  /// borró entre elegirlo y leerlo).
  static Future<PickedPhoto?> _photo(PhotoFile file) async {
    final Uint8List bytes;
    try {
      bytes = await file.read();
    } on Exception catch (error) {
      debugPrint('No se pudo leer «${file.name}»: $error');
      return null;
    }
    if (supportedPhotoType(bytes) == null) return null;
    return PickedPhoto(
      name: file.name,
      bytes: await shrinkPhoto(bytes),
      takenOn: photoTakenDate(bytes),
    );
  }
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());
