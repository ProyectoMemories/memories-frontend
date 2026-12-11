/// Medidas de la maqueta que comparten varias pantallas (specs/clean-code).
/// Un número que sale una sola vez se queda en su pantalla.
abstract final class AppLayout {
  /// Columna de auth, avisos y hojas: en pantallas anchas no pasa de esto.
  static const narrowWidth = 420.0;

  /// Inicio y Perfil, que muestran tarjetas: un poco más anchas.
  static const wideWidth = 720.0;
}

/// Espacios verticales que más se repiten.
abstract final class AppSpacing {
  /// Entre dos campos de un formulario.
  static const betweenFields = 12.0;

  /// Antes del error general de un formulario o de un aviso.
  static const beforeMessage = 14.0;

  /// Entre dos bloques con etiqueta de un formulario (CATEGORÍA, FECHA).
  static const betweenSections = 16.0;
}
