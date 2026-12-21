import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'photo_files.dart' show PhotoFile;
import 'photo_type.dart';

// El import condicional de photo_picker.dart toma este archivo en web.
export 'photo_files.dart' show PhotoFile;

/// Abre el selector de archivos del navegador solo con JPEG, PNG y WebP
/// (RN-37). `image_picker` en web pide "cualquier imagen" (`image/*`), y
/// así se podía elegir un SVG que después la API rechazaba. El diálogo igual
/// deja pasar a "Todos los archivos": `PhotoPicker` revisa los bytes.
///
/// Devuelve los archivos sin leer: `PhotoPicker` corta en el límite y los
/// lee de a uno.
Future<List<PhotoFile>> pickPhotoFiles({required bool multiple}) async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = [
      ...supportedPhotoExtensions,
      'image/jpeg',
      'image/png',
      'image/webp',
    ].join(',')
    ..multiple = multiple;
  // Dentro del documento (oculto), como hacen los selectores de Flutter: un
  // input suelto puede no abrir el diálogo en algunos navegadores.
  input.style.display = 'none';
  web.document.body!.append(input);
  final chosen = Completer<List<PhotoFile>>();
  input
    ..onchange = ((web.Event _) {
      if (chosen.isCompleted) return;
      final files = input.files;
      chosen.complete([
        for (var i = 0; i < (files?.length ?? 0); i++) _lazy(files!.item(i)!),
      ]);
    }).toJS
    // "cancel" existe desde Chrome 113, Firefox 91 y Safari 16.4.
    ..oncancel = ((web.Event _) {
      if (!chosen.isCompleted) chosen.complete(const []);
    }).toJS
    ..click();
  try {
    return await chosen.future;
  } finally {
    input.remove();
  }
}

PhotoFile _lazy(web.File file) => (
  name: file.name,
  read: () async => (await file.arrayBuffer().toDart).toDart.asUint8List(),
);
