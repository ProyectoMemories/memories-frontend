import 'dart:typed_data';

import 'package:gal/gal.dart';

import 'photo_saver.dart';

/// Álbum de la galería donde quedan las fotos descargadas (D105 (3)).
const _album = 'Memories';

/// Android: `gal` guarda los bytes en la galería y le pone la extensión
/// según el formato real, así que el nombre va sin ella. En Android 10 o
/// anterior pide el permiso de almacenamiento la primera vez.
Future<void> savePhoto(
  Uint8List bytes,
  String fileName,
  String? contentType,
) async {
  final dot = fileName.lastIndexOf('.');
  final name = dot > 0 ? fileName.substring(0, dot) : fileName;
  try {
    await Gal.putImageBytes(bytes, album: _album, name: name);
  } on GalException catch (error) {
    throw switch (error.type) {
      GalExceptionType.permissionDenied => const PhotoSaveError(
        PhotoSaveProblem.denied,
      ),
      GalExceptionType.notEnoughSpace => const PhotoSaveError(
        PhotoSaveProblem.noSpace,
      ),
      _ => error,
    };
  }
}
