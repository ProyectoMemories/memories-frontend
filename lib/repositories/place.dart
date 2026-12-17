import 'photo.dart';

/// Un lugar del buscador (HU-23): `name` corto y `detail` con localidad,
/// región y país, como los arma la API.
class Place {
  const Place({
    required this.name,
    required this.detail,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String detail;
  final double latitude;
  final double longitude;

  static const maxNameLength = 150;

  /// El lugar que se guarda en la foto (P2): el nombre y el tramo antes del
  /// país ("Machu Picchu, Cusco"); con un solo tramo, ese ("Lima, Perú").
  PhotoLocation toLocation() {
    final parts = [
      for (final part in detail.split(','))
        if (part.trim().isNotEmpty) part.trim(),
    ];
    final region = switch (parts.length) {
      0 => null,
      1 => parts.single,
      _ => parts[parts.length - 2],
    };
    final full = region == null || region == name ? name : '$name, $region';
    return PhotoLocation(_cut(full), latitude, longitude);
  }

  // Por puntos de código, como cuenta la API (Python `len`): así un emoji
  // no queda partido por la mitad.
  static String _cut(String text) {
    final chars = text.runes.toList();
    if (chars.length <= maxNameLength) return text;
    return String.fromCharCodes(chars.take(maxNameLength)).trimRight();
  }
}
