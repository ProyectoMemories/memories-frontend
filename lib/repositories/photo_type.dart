import 'dart:typed_data';

/// Los formatos que acepta la API (RN-37): JPEG, PNG y WebP.
const supportedPhotoExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

/// El tipo de la foto según sus primeros bytes, no según el nombre: un SVG o
/// un HTML con nombre de imagen no pasa. Null si no es uno de los aceptados.
String? supportedPhotoType(Uint8List bytes) {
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
