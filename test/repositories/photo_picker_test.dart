import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memories/repositories/photo_picker.dart';

/// Doble de [ImagePicker] que guarda lo que se le pidió y devuelve [files].
class _FakeImagePicker extends ImagePicker {
  List<XFile> files = [];
  final calls = <Map<String, Object?>>[];

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    calls.add({
      'maxWidth': maxWidth,
      'maxHeight': maxHeight,
      'imageQuality': imageQuality,
      'limit': limit,
      'requestFullMetadata': requestFullMetadata,
    });
    return files;
  }

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    calls.add({
      'source': source,
      'maxWidth': maxWidth,
      'maxHeight': maxHeight,
      'imageQuality': imageQuality,
      'requestFullMetadata': requestFullMetadata,
    });
    return files.firstOrNull;
  }
}

// En Android el nombre sale de la ruta; sin ella, fuera de la web, queda
// vacío.
XFile _file(String name, List<int> bytes) =>
    XFile.fromData(Uint8List.fromList(bytes), name: name, path: name);

void main() {
  late _FakeImagePicker picker;

  setUp(() => picker = _FakeImagePicker());

  group('pickMany', () {
    test('reduce a 3840 px con calidad 90, hasta 20 (P2)', () async {
      picker.files = [
        _file('a.jpg', [1]),
        _file('b.png', [2, 3]),
      ];

      final photos = await PhotoPicker(picker).pickMany();

      expect(picker.calls.single, {
        'maxWidth': 3840.0,
        'maxHeight': 3840.0,
        'imageQuality': 90,
        'limit': 20,
        'requestFullMetadata': false,
      });
      expect(photos.map((photo) => photo.name), ['a.jpg', 'b.png']);
      expect(photos.last.bytes, [2, 3]);
    });

    test('pasa el límite pedido', () async {
      await PhotoPicker(picker).pickMany(limit: 5);

      expect(picker.calls.single['limit'], 5);
    });

    test('si se cancela, la lista queda vacía', () async {
      expect(await PhotoPicker(picker).pickMany(), isEmpty);
    });
  });

  group('pickOne', () {
    test('elige de la galería con el mismo tamaño y calidad', () async {
      picker.files = [
        _file('portada.jpg', [9]),
      ];

      final photo = await PhotoPicker(picker).pickOne();

      expect(picker.calls.single, {
        'source': ImageSource.gallery,
        'maxWidth': 3840.0,
        'maxHeight': 3840.0,
        'imageQuality': 90,
        'requestFullMetadata': false,
      });
      expect(photo?.name, 'portada.jpg');
      expect(photo?.bytes, [9]);
    });

    test('si se cancela, devuelve null', () async {
      expect(await PhotoPicker(picker).pickOne(), isNull);
    });
  });
}
