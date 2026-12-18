import 'dart:typed_data';

import 'photo.dart';

/// Fecha de toma guardada por la cámara en un JPEG, o null si no la hay
/// (HU-25, D101). Lee solo `DateTimeOriginal` (0x9003) o, si falta,
/// `DateTimeDigitized` (0x9004) del IFD de EXIF. Nunca sigue el puntero al
/// GPS ni lee otros datos de la cámara. Ante cualquier byte raro devuelve
/// null: una foto sin fecha empieza con la fecha inicial, sin error.
PhotoDate? photoTakenDate(Uint8List bytes) {
  // En web, ByteData no revisa los límites en Dart: un byte fuera del
  // archivo llega como ArgumentError, no como RangeError (que lo extiende).
  try {
    final tiff = _findExifTiff(ByteData.sublistView(bytes));
    return tiff == null ? null : _readDate(tiff);
  } on ArgumentError {
    return null;
  } on FormatException {
    return null;
  }
}

const _exifIfdPointer = 0x8769;
const _dateTimeOriginal = 0x9003;
const _dateTimeDigitized = 0x9004;
const _asciiType = 2;
const _dateLength = 20; // "AAAA:MM:DD HH:MM:SS" y el cero final.

/// El bloque TIFF dentro del segmento APP1 "Exif", recorriendo los
/// segmentos del JPEG hasta el inicio de la imagen.
ByteData? _findExifTiff(ByteData data) {
  if (data.lengthInBytes < 4 || data.getUint16(0) != 0xFFD8) return null;
  var offset = 2;
  while (offset + 4 <= data.lengthInBytes) {
    if (data.getUint8(offset) != 0xFF) return null;
    // Los 0xFF de relleno antes de un marcador son válidos.
    if (data.getUint8(offset + 1) == 0xFF) {
      offset++;
      continue;
    }
    final marker = data.getUint8(offset + 1);
    // SOS: empieza la imagen; EOI: terminó. Ya no hay metadatos.
    if (marker == 0xDA || marker == 0xD9) return null;
    final length = data.getUint16(offset + 2);
    if (length < 2) return null;
    final body = offset + 4;
    final end = offset + 2 + length;
    if (end > data.lengthInBytes) return null;
    if (marker == 0xE1 && _isExifHeader(data, body, end)) {
      return ByteData.sublistView(data, body + 6, end);
    }
    offset = end;
  }
  return null;
}

bool _isExifHeader(ByteData data, int start, int end) {
  const header = [0x45, 0x78, 0x69, 0x66, 0, 0]; // "Exif\0\0"
  if (end - start < header.length) return false;
  for (var i = 0; i < header.length; i++) {
    if (data.getUint8(start + i) != header[i]) return false;
  }
  return true;
}

PhotoDate? _readDate(ByteData tiff) {
  final endian = switch (tiff.getUint16(0)) {
    0x4949 => Endian.little, // "II"
    0x4D4D => Endian.big, // "MM"
    _ => null,
  };
  if (endian == null || tiff.getUint16(2, endian) != 42) return null;
  final ifd0 = tiff.getUint32(4, endian);
  final exifIfd = _entryValue(tiff, ifd0, _exifIfdPointer, endian);
  if (exifIfd == null) return null;
  return _dateAt(tiff, exifIfd, _dateTimeOriginal, endian) ??
      _dateAt(tiff, exifIfd, _dateTimeDigitized, endian);
}

/// El desplazamiento de 4 bytes de la entrada [tag] del IFD en [ifd].
int? _entryValue(ByteData tiff, int ifd, int tag, Endian endian) {
  final entry = _findEntry(tiff, ifd, tag, endian);
  return entry == null ? null : tiff.getUint32(entry + 8, endian);
}

int? _findEntry(ByteData tiff, int ifd, int tag, Endian endian) {
  final count = tiff.getUint16(ifd, endian);
  for (var i = 0; i < count; i++) {
    final entry = ifd + 2 + i * 12;
    if (tiff.getUint16(entry, endian) == tag) return entry;
  }
  return null;
}

PhotoDate? _dateAt(ByteData tiff, int ifd, int tag, Endian endian) {
  final entry = _findEntry(tiff, ifd, tag, endian);
  if (entry == null) return null;
  if (tiff.getUint16(entry + 2, endian) != _asciiType) return null;
  if (tiff.getUint32(entry + 4, endian) < _dateLength - 1) return null;
  final start = tiff.getUint32(entry + 8, endian);
  final text = String.fromCharCodes(
    Uint8List.sublistView(tiff, start, start + 10),
  );
  return _parseDate(text);
}

/// "AAAA:MM:DD" a una fecha completa; null si no es una fecha real.
PhotoDate? _parseDate(String text) {
  final match = RegExp(r'^(\d{4}):(\d{2}):(\d{2})$').firstMatch(text);
  if (match == null) return null;
  final [year, month, day] = [
    for (final group in [1, 2, 3]) int.parse(match.group(group)!),
  ];
  if (month < 1 || month > 12 || day < 1) return null;
  if (day > DateTime.utc(year, month + 1, 0).day) return null;
  return PhotoDate(year, month, day);
}
