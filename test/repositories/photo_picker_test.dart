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

/// Un archivo que ya no se puede leer (se borró después de elegirlo).
class _GoneFile extends XFile {
  _GoneFile(super.path);

  @override
  Future<Uint8List> readAsBytes() => Future.error(Exception('no existe'));
}

// En Android el nombre sale de la ruta; sin ella, fuera de la web, queda
// vacío.
XFile _file(String name, List<int> bytes) =>
    XFile.fromData(Uint8List.fromList(bytes), name: name, path: name);

// Las primeras bytes de cada formato: con eso basta para reconocerlo.
const _jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 1];
const _png = [0x89, 0x50, 0x4E, 0x47, 2, 3];
const _webp = [0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50];
final _svg = '<?xml version="1.0"?><svg></svg>'.codeUnits;

void main() {
  late _FakeImagePicker picker;

  setUp(() => picker = _FakeImagePicker());

  group('pickMany', () {
    test('reduce a 3840 px con calidad 90, hasta 20 (P2)', () async {
      picker.files = [_file('a.jpg', _jpeg), _file('b.png', _png)];

      final pick = await PhotoPicker(picker).pickMany();
      final photos = pick.photos;

      expect(picker.calls.single, {
        'maxWidth': 3840.0,
        'maxHeight': 3840.0,
        'imageQuality': 90,
        'limit': 20,
        'requestFullMetadata': false,
      });
      expect(photos.map((photo) => photo.name), ['a.jpg', 'b.png']);
      expect(photos.last.bytes, _png);
      expect(pick.rejected, isEmpty);
    });

    test('acepta WebP; lo que no es JPEG, PNG ni WebP no se agrega', () async {
      picker.files = [
        _file('logo.svg', _svg),
        _file('c.webp', _webp),
        // El nombre no engaña: se miran los bytes.
        _file('pagina.jpg', '<html></html>'.codeUnits),
      ];

      final pick = await PhotoPicker(picker).pickMany();

      expect(pick.photos.map((photo) => photo.name), ['c.webp']);
      expect(pick.rejected, ['logo.svg', 'pagina.jpg']);
    });

    test('pasa el límite pedido', () async {
      await PhotoPicker(picker).pickMany(limit: 5);

      expect(picker.calls.single['limit'], 5);
    });

    test('corta en el límite antes de leer y avisa que sobraron', () async {
      picker.files = [
        _file('a.jpg', _jpeg),
        _file('b.jpg', _jpeg),
        _GoneFile('c.jpg'),
      ];

      final pick = await PhotoPicker(picker).pickMany(limit: 2);

      // c.jpg no se leyó: si se hubiera leído, estaría en rejected.
      expect(pick.photos.map((photo) => photo.name), ['a.jpg', 'b.jpg']);
      expect(pick.rejected, isEmpty);
      expect(pick.tooMany, isTrue);
    });

    test('un archivo que no se puede leer no rompe la elección', () async {
      picker.files = [_GoneFile('borrada.jpg'), _file('a.jpg', _jpeg)];

      final pick = await PhotoPicker(picker).pickMany();

      expect(pick.photos.map((photo) => photo.name), ['a.jpg']);
      expect(pick.rejected, ['borrada.jpg']);
      expect(pick.tooMany, isFalse);
    });

    test('si se cancela, la lista queda vacía', () async {
      expect((await PhotoPicker(picker).pickMany()).isEmpty, isTrue);
    });
  });

  group('pickOne', () {
    test('elige de la galería con el mismo tamaño y calidad', () async {
      picker.files = [_file('portada.jpg', _jpeg)];

      final photo = (await PhotoPicker(picker).pickOne()).photos.single;

      expect(picker.calls.single, {
        'source': ImageSource.gallery,
        'maxWidth': 3840.0,
        'maxHeight': 3840.0,
        'imageQuality': 90,
        'requestFullMetadata': false,
      });
      expect(photo.name, 'portada.jpg');
      expect(photo.bytes, _jpeg);
    });

    test('un SVG no se elige: vuelve con su nombre', () async {
      picker.files = [_file('logo.svg', _svg)];

      final pick = await PhotoPicker(picker).pickOne();

      expect(pick.photos, isEmpty);
      expect(pick.rejected, ['logo.svg']);
    });

    test('si se cancela, queda vacía', () async {
      expect((await PhotoPicker(picker).pickOne()).isEmpty, isTrue);
    });
  });
}
