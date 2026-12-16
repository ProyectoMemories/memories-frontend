import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'photo.dart';

/// Elige imágenes en la galería (Android) o en el disco (web) y las deja
/// listas para subir, sin tipos de `image_picker` fuera de aquí (design.md
/// §12.2). En los tests se reemplaza por un doble.
class PhotoPicker {
  PhotoPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  /// Cuántas fotos se suben por vez (HU-17).
  static const maxPerBatch = 20;

  // P2: una foto de 12 MP queda en 1 a 3 MB, bajo el tope de 5 MB (RN-38),
  // y se ve bien en una pantalla 4K.
  static const _maxSide = 3840.0;
  static const _quality = 90;

  final ImagePicker _picker;

  /// Varias fotos para subir al álbum; vacía si la persona cancela.
  Future<List<PickedPhoto>> pickMany({int limit = maxPerBatch}) async {
    final files = await _picker.pickMultiImage(
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
      limit: limit,
      // La app no lee los metadatos (D59): así no pide más permisos.
      requestFullMetadata: false,
    );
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

  static Future<PickedPhoto> _toPicked(XFile file) async =>
      PickedPhoto(name: file.name, bytes: await file.readAsBytes());
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());
