import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Web: el navegador guarda la foto como cualquier descarga, con un enlace
/// `download` que se toca y se quita (design §17.2). La URL de la foto en
/// memoria se libera un rato después: algunos navegadores cancelan la
/// descarga si se libera en el mismo instante.
const _keepUrl = Duration(seconds: 30);

Future<void> savePhoto(
  Uint8List bytes,
  String fileName,
  String? contentType,
) async {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: contentType ?? 'image/jpeg'),
  );
  final url = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(link);
  try {
    link.click();
  } finally {
    link.remove();
    Timer(_keepUrl, () => web.URL.revokeObjectURL(url));
  }
}
