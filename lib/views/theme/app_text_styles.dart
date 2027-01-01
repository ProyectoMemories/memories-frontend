import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Los textos del álbum (A5, design.md §18.1): Nunito Sans, como el resto
/// del texto de la app. El mockup usaba Fraunces itálica, pero desentonaba
/// con lo demás (prueba manual de M1, 2026-12-29). El mismo estilo en el
/// campo (16), la tarjeta (15), "Foto" (17) y la descripción del álbum (15).
TextStyle quoteStyle(double fontSize) => TextStyle(
  fontFamily: AppFonts.text,
  fontWeight: FontWeight.w400,
  fontSize: fontSize,
  height: 1.5,
  color: AppColors.textPrimary,
);

/// Entre comillas tipográficas, como en el mockup.
String quoted(String text) => '“${text.trim()}”';
