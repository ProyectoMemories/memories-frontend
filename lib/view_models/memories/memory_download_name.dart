/// Nombre del archivo al descargar un recuerdo (HU-06, P7): el título sin los
/// símbolos que no sirven en un archivo y, en un libro, el número de página
/// con dos cifras: `Amanecer en Machu Picchu-01.jpg`. Un collage va sin
/// número.
String memoryDownloadName(String title, int position, int pageCount) {
  final base = _safeTitle(title);
  if (pageCount <= 1) return '$base.jpg';
  final digits = pageCount.toString().length.clamp(2, 3);
  return '$base-${position.toString().padLeft(digits, '0')}.jpg';
}

// Windows, Android y los navegadores rechazan o cambian estos caracteres.
final _unsafe = RegExp(r'[\\/:*?"<>|\x00-\x1F]');
final _spaces = RegExp(r'\s+');

String _safeTitle(String title) {
  final clean = title
      .replaceAll(_unsafe, ' ')
      .replaceAll(_spaces, ' ')
      .trim()
      // Un nombre que termina en punto se ve raro y Windows lo recorta.
      .replaceAll(RegExp(r'\.+$'), '');
  return clean.isEmpty ? 'recuerdo' : clean;
}
