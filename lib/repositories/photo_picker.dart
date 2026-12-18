import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'photo.dart';
import 'photo_shrink.dart' if (dart.library.js_interop) 'photo_shrink_web.dart';
import 'photo_taken_date.dart';

/// Elige imágenes en la galería (Android) o en el disco (web) y las deja
/// listas para subir, con la fecha de toma si la traen (HU-25), sin tipos de
/// `image_picker` fuera de aquí (design.md §12.2 y §15.1). En los tests se
/// reemplaza por un doble.
class PhotoPicker {
  PhotoPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  /// Cuántas fotos se suben por vez (HU-17).
  static const maxPerBatch = 20;

  // A4a P2: una foto de 12 MP queda en 1 a 3 MB, bajo el tope de 5 MB
  // (RN-38), y se ve bien en una pantalla 4K. En web, image_picker perdería
  // la fecha al achicar: llega el original y lo achica shrinkPhoto (A4d P2).
  static const double? _maxSide = kIsWeb ? null : 3840;
  static const int? _quality = kIsWeb ? null : 90;

  final ImagePicker _picker;

  /// Varias fotos para subir al álbum; vacía si la persona cancela.
  Future<List<PickedPhoto>> pickMany({int limit = maxPerBatch}) async {
    final files = await _picker.pickMultiImage(
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
      limit: limit,
      // La fecha se lee de los bytes (D101): no hace falta pedir más permisos.
      requestFullMetadata: false,
    );
    // De a una: en web cada original puede pesar 20 MB.
    return [for (final file in files) await _toPicked(file)];
  }

  /// Una imagen para la portada; null si la persona cancela.
  Future<PickedPhoto?> pickOne() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
      requestFullMetadata: false,
    );
    return file == null ? null : _toPicked(file);
  }

  static Future<PickedPhoto> _toPicked(XFile file) async {
    final bytes = await file.readAsBytes();
    return PickedPhoto(
      name: file.name,
      bytes: await shrinkPhoto(bytes),
      takenOn: photoTakenDate(bytes),
    );
  }
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());
