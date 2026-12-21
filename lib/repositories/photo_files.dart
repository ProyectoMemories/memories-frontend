import 'dart:typed_data';

/// Un archivo elegido, sin leer todavía: se lee de a uno al revisarlo, para
/// no tener en memoria todos los originales a la vez (cada uno puede pesar
/// 20 MB en web).
typedef PhotoFile = ({String name, Future<Uint8List> Function() read});

/// En Android se elige con `image_picker` (la galería solo muestra fotos):
/// esto solo existe en web (photo_files_web.dart).
Future<List<PhotoFile>> pickPhotoFiles({required bool multiple}) =>
    throw UnsupportedError('Solo en web');
