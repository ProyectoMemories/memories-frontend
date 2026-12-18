import 'dart:js_interop';
import 'dart:math';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

// Las mismas medidas que image_picker en Android (A4a P2).
const _maxSide = 3840;
const _quality = 0.9;

/// Achica en el navegador una foto ya leída (design §15.1, P2 de A4d).
/// `image_picker_for_web` lo hace con `imageQuality`, pero así la foto llega
/// sin su fecha; por eso se elige el original, se lee la fecha y después se
/// achica aquí, igual que lo haría él: con un canvas, en el mismo formato y
/// con calidad 90. Un PNG o WebP que no pasa de 3840 px queda como está.
Future<Uint8List> shrinkPhoto(Uint8List bytes) async {
  final type = _imageType(bytes);
  if (type == null) return bytes;
  final web.ImageBitmap bitmap;
  try {
    final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: type));
    // Aplica la orientación del EXIF, que el archivo nuevo ya no tendrá.
    bitmap = await web.window.createImageBitmap(blob).toDart;
  } on Object {
    // Una imagen que el navegador no abre sigue tal cual: la API decide si
    // la acepta y muestra su error ("No es JPEG, PNG ni WebP.").
    return bytes;
  }
  try {
    final scale = min(1, _maxSide / max(bitmap.width, bitmap.height));
    if (scale == 1 && type != 'image/jpeg') return bytes;
    final shrunk = await _draw(bitmap, scale, type);
    // Un JPEG ya comprimido puede crecer al volver a guardarlo.
    return scale == 1 && shrunk.length >= bytes.length ? bytes : shrunk;
  } on Object {
    // Sin canvas o sin memoria: sube el original y la API pone el tope de
    // 5 MB ("Pesa más de 5 MB.").
    return bytes;
  } finally {
    bitmap.close();
  }
}

Future<Uint8List> _draw(web.ImageBitmap bitmap, num scale, String type) async {
  final width = (bitmap.width * scale).round();
  final height = (bitmap.height * scale).round();
  final canvas = web.OffscreenCanvas(width, height);
  (canvas.getContext('2d')! as web.OffscreenCanvasRenderingContext2D).drawImage(
    bitmap,
    0,
    0,
    width,
    height,
  );
  final blob = await canvas
      .convertToBlob(web.ImageEncodeOptions(type: type, quality: _quality))
      .toDart;
  return (await blob.arrayBuffer().toDart).toDart.asUint8List();
}

/// El tipo por los primeros bytes, no por el nombre del archivo.
String? _imageType(Uint8List bytes) {
  bool startsWith(List<int> magic, [int at = 0]) {
    if (bytes.length < at + magic.length) return false;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[at + i] != magic[i]) return false;
    }
    return true;
  }

  if (startsWith([0xFF, 0xD8, 0xFF])) return 'image/jpeg';
  if (startsWith([0x89, 0x50, 0x4E, 0x47])) return 'image/png';
  if (startsWith([0x52, 0x49, 0x46, 0x46]) &&
      startsWith([0x57, 0x45, 0x42, 0x50], 8)) {
    return 'image/webp';
  }
  return null;
}
