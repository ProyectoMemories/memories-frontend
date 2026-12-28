import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Los textos del álbum (A5, design.md §18.1): Fraunces itálica, como una
/// cita. El mismo estilo en el campo (16), la tarjeta (15) y "Foto" (17).
TextStyle quoteStyle(double fontSize) => TextStyle(
  fontFamily: AppFonts.titles,
  fontStyle: FontStyle.italic,
  fontWeight: FontWeight.w500,
  fontSize: fontSize,
  height: 1.45,
  color: AppColors.textPrimary,
);

/// Entre comillas tipográficas, como en el mockup.
String quoted(String text) => '“${text.trim()}”';
