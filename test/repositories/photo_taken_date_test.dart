import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/repositories/photo_taken_date.dart';

/// Un JPEG mínimo con un APP1 "Exif": IFD0 con el puntero al IFD de EXIF,
/// y ese IFD con las fechas que se pasen (etiqueta → texto).
Uint8List jpegWithExif(
  Map<int, String> dates, {
  Endian endian = Endian.little,
}) {
  final tiff = _tiff(dates, endian);
  final app1 = BytesBuilder()
    ..add([0x45, 0x78, 0x69, 0x66, 0, 0]) // "Exif\0\0"
    ..add(tiff);
  final length = app1.length + 2;
  return Uint8List.fromList([
    0xFF, 0xD8, // SOI
    0xFF, 0xE0, 0x00, 0x04, 0x00, 0x00, // un APP0 cualquiera antes
    0xFF, 0xE1, length >> 8, length & 0xFF,
    ...app1.toBytes(),
    0xFF, 0xDA, 0x00, 0x02, // SOS
    0xFF, 0xD9, // EOI
  ]);
}

List<int> _tiff(Map<int, String> dates, Endian endian) {
  const ifd0 = 8;
  const exifIfd = ifd0 + 2 + 12 + 4;
  final valuesStart = exifIfd + 2 + dates.length * 12 + 4;
  final data = ByteData(valuesStart + dates.length * 20);
  data
    ..setUint16(0, endian == Endian.little ? 0x4949 : 0x4D4D)
    ..setUint16(2, 42, endian)
    ..setUint32(4, ifd0, endian)
    // IFD0: una entrada, el puntero al IFD de EXIF (tipo LONG).
    ..setUint16(ifd0, 1, endian)
    ..setUint16(ifd0 + 2, 0x8769, endian)
    ..setUint16(ifd0 + 4, 4, endian)
    ..setUint32(ifd0 + 6, 1, endian)
    ..setUint32(ifd0 + 10, exifIfd, endian)
    ..setUint16(exifIfd, dates.length, endian);
  var i = 0;
  for (final MapEntry(key: tag, value: text) in dates.entries) {
    final entry = exifIfd + 2 + i * 12;
    final value = valuesStart + i * 20;
    data
      ..setUint16(entry, tag, endian)
      ..setUint16(entry + 2, 2, endian) // ASCII
      ..setUint32(entry + 4, 20, endian)
      ..setUint32(entry + 8, value, endian);
    for (final (j, unit) in text.codeUnits.indexed) {
      data.setUint8(value + j, unit);
    }
    i++;
  }
  return data.buffer.asUint8List();
}

const original = 0x9003;
const digitized = 0x9004;

void main() {
  test('lee DateTimeOriginal en orden II', () {
    final bytes = jpegWithExif({original: '2019:07:28 16:05:11'});

    expect(photoTakenDate(bytes), const PhotoDate(2019, 7, 28));
  });

  test('lee DateTimeOriginal en orden MM', () {
    final bytes = jpegWithExif({
      original: '2001:02:03 08:00:00',
    }, endian: Endian.big);

    expect(photoTakenDate(bytes), const PhotoDate(2001, 2, 3));
  });

  test('prefiere DateTimeOriginal a DateTimeDigitized', () {
    final bytes = jpegWithExif({
      digitized: '2020:01:01 00:00:00',
      original: '2019:12:31 23:59:59',
    });

    expect(photoTakenDate(bytes), const PhotoDate(2019, 12, 31));
  });

  test('sin DateTimeOriginal usa DateTimeDigitized', () {
    final bytes = jpegWithExif({digitized: '2015:05:09 10:00:00'});

    expect(photoTakenDate(bytes), const PhotoDate(2015, 5, 9));
  });

  test('sin fechas en el EXIF da null', () {
    expect(photoTakenDate(jpegWithExif({})), isNull);
  });

  test('un JPEG sin EXIF da null', () {
    final bytes = Uint8List.fromList([
      0xFF,
      0xD8,
      0xFF,
      0xDA,
      0,
      2,
      0xFF,
      0xD9,
    ]);

    expect(photoTakenDate(bytes), isNull);
  });

  test('una fecha imposible da null', () {
    for (final text in [
      '0000:00:00 00:00:00',
      '2023:02:30 10:00:00',
      '    :  :     :  :  ',
    ]) {
      expect(
        photoTakenDate(jpegWithExif({original: text})),
        isNull,
        reason: text,
      );
    }
  });

  test('cortado en cualquier punto da null, nunca un error', () {
    final bytes = jpegWithExif({original: '2019:07:28 16:05:11'});

    // Hasta el final del APP1: después, la fecha ya está completa.
    for (var length = 0; length < bytes.length - 6; length++) {
      expect(
        photoTakenDate(Uint8List.sublistView(bytes, 0, length)),
        isNull,
        reason: 'cortado en $length',
      );
    }
  });

  test('con largos y punteros falsos da null, nunca un error', () {
    final good = jpegWithExif({original: '2019:07:28 16:05:11'});
    // Cada byte del bloque TIFF puesto en 0xFF: largos y punteros que se
    // salen del archivo.
    for (var i = 18; i < good.length - 6; i++) {
      final bytes = Uint8List.fromList(good)..[i] = 0xFF;
      expect(() => photoTakenDate(bytes), returnsNormally, reason: 'byte $i');
    }
  });

  test('un PNG da null', () {
    final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 13, 10, 26, 10]);

    expect(photoTakenDate(png), isNull);
  });
}
