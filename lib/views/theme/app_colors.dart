import 'package:flutter/painting.dart';

/// Colores del mockup "Recuerdos 4.0" (design.md §3). Ninguna pantalla
/// escribe un color suelto: todo sale de aquí o del tema.
abstract final class AppColors {
  static const background = Color(0xFFF4ECDF);
  static const surface = Color(0xFFFFFBF4);
  static const primary = Color(0xFF7A2E2A);
  static const primaryPressed = Color(0xFF5E2220);
  static const onPrimary = Color(0xFFFFFBF4);
  static const textPrimary = Color(0xFF2B211B);
  static const textSecondary = Color(0xFF6B5B4E);
  static const label = Color(0xFF5A4A3E);
  static const border = Color(0xFFDCCDB8);
  static const divider = Color(0xFFE7DAC6);
  static const iconTile = Color(0xFFEADDC9);

  /// Barrita para arrastrar las hojas inferiores.
  static const sheetHandle = Color(0xFFCBBBA4);
  static const progressTrack = Color(0xFFE3D3BC);
  static const toast = Color(0xFF2B211B);

  /// Dorado del mockup: el visto de los avisos y el borde del texto de una
  /// foto (V4Foto).
  static const accent = Color(0xFFE2A93B);
  static const toastIcon = accent;
  static const danger = Color(0xFFA3261F);

  /// Visor del recuerdo (V4RecuerdoLibro, M1 design §3): fondo oscuro, botones,
  /// textos atenuados, "Eliminar" y la barra de una página por ver.
  static const viewerBackground = Color(0xFF2A1F1A);
  static const viewerSurface = Color(0xFF3A2C24);
  static const viewerText = background;
  static const viewerMuted = Color(0xFFCBBBA4);
  static const viewerDanger = Color(0xFFF2B8B0);
  static const viewerTrack = label;

  /// Fondo del mapa mientras llegan las teselas o si no cargan (A4b, V4Foto).
  static const mapBackground = Color(0xFFE6DCC8);

  /// Fondo de la atribución del mapa: `surface` al 85 %.
  static const mapAttribution = Color(0xD9FFFBF4);

  /// Fotos de ejemplo de las polaroids de Iniciar sesión.
  static const polaroidPhotos = [
    Color(0xFF8B6446),
    Color(0xFFA0785A),
    Color(0xFF6E5A48),
  ];

  /// Donde irá la portada de un álbum, según su categoría (design de albums
  /// §4). Son los colores de las fotos de relleno del mockup.
  static const coverWood = Color(0xFF8B6446);
  static const coverEarth = Color(0xFF6E5A48);
  static const coverSand = Color(0xFFA0785A);
  static const coverRose = Color(0xFF7C5850);
  static const coverOlive = Color(0xFF857A55);
  static const coverMoss = Color(0xFF5F6B5A);

  /// Degradado bajo la categoría sobre una portada: `textPrimary` del 0 al
  /// 60 %.
  static const coverShadeClear = Color(0x002B211B);
  static const coverShade = Color(0x992B211B);

  /// Chip sin elegir y borde punteado de "Personalizada".
  static const chipText = Color(0xFF3E3128);
  static const chipDashed = Color(0xFFB9A88F);

  /// Avatar con iniciales de Perfil: el segundo color de las fotos.
  static const avatar = Color(0xFFA0785A);

  /// Sombra de las polaroids: `textPrimary` al 14 %.
  static const polaroidShadow = Color(0x242B211B);
}

/// Familias declaradas en `pubspec.yaml` (D79).
abstract final class AppFonts {
  /// Títulos: Fraunces.
  static const titles = 'Fraunces';

  /// Texto: Nunito Sans.
  static const text = 'NunitoSans';
}
