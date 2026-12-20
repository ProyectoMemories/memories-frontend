import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'photo_type.dart';

/// Abre el selector de archivos del navegador solo con JPEG, PNG y WebP
/// (RN-37). `image_picker` en web pide "cualquier imagen" (`image/*`), y
/// así se podía elegir un SVG que después la API rechazaba. El diálogo igual
/// deja pasar a "Todos los archivos": `PhotoPicker` revisa los bytes.
Future<List<({String name, Uint8List bytes})>> pickPhotoFiles({
  required bool multiple,
}) async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = [
      ...supportedPhotoExtensions,
      'image/jpeg',
      'image/png',
      'image/webp',
    ].join(',')
    ..multiple = multiple;
  final chosen = Completer<List<web.File>>();
  input
    ..onchange = ((web.Event _) {
      final files = input.files;
      if (chosen.isCompleted) return;
      chosen.complete([
        for (var i = 0; i < (files?.length ?? 0); i++) files!.item(i)!,
      ]);
    }).toJS
    ..oncancel = ((web.Event _) {
      if (!chosen.isCompleted) chosen.complete(const []);
    }).toJS
    ..click();
  // De a una: cada original puede pesar 20 MB.
  return [
    for (final file in await chosen.future)
      (
        name: file.name,
        bytes: (await file.arrayBuffer().toDart).toDart.asUint8List(),
      ),
  ];
}
