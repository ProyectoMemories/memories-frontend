import 'dart:typed_data';

/// En Android se elige con `image_picker` (la galería solo muestra fotos):
/// esto solo existe en web (photo_files_web.dart).
Future<List<({String name, Uint8List bytes})>> pickPhotoFiles({
  required bool multiple,
}) => throw UnsupportedError('Solo en web');
