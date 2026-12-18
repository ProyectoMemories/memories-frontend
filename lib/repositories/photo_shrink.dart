import 'dart:typed_data';

/// En Android, `image_picker` ya achica la foto y copia su fecha (design
/// §15.1): aquí no hay nada que hacer. En web se usa photo_shrink_web.dart.
Future<Uint8List> shrinkPhoto(Uint8List bytes) async => bytes;
