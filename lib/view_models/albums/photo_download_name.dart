import '../../repositories/photo.dart';

/// Nombre del archivo al descargar una foto (HU-34, D105 (4)):
/// `memories-2026-03-12-a1b2c3d4.jpg`. La fecha va según lo que se sabe de
/// ella (RN-85) y no lleva el nombre del álbum, que puede tener símbolos que
/// no sirven en un archivo.
String photoDownloadName(Photo photo, String? contentType) {
  final id = photo.id.replaceAll('-', '');
  final shortId = id.length > 8 ? id.substring(0, 8) : id;
  return 'memories-${_date(photo.takenOn)}-$shortId.${_extension(contentType)}';
}

String _date(PhotoDate date) => [
  date.year.toString().padLeft(4, '0'),
  if (date.month case final month?) _twoDigits(month),
  if ((date.month, date.day) case (_?, final day?)) _twoDigits(day),
].join('-');

String _twoDigits(int value) => value.toString().padLeft(2, '0');

// La API guarda JPEG, PNG o WebP (RN-37); si no dice el tipo, JPEG.
String _extension(String? contentType) =>
    switch (contentType?.split(';').first.trim().toLowerCase()) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
