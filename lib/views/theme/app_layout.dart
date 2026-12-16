/// Medidas de la maqueta que comparten varias pantallas (specs/clean-code).
/// Un número que sale una sola vez se queda en su pantalla.
abstract final class AppLayout {
  /// Solo Iniciar sesión, que va centrada bajo su polaroid como en el mockup.
  static const narrowWidth = 420.0;

  /// Todas las demás pantallas y las hojas, en la web: un solo ancho para
  /// toda la app (pedido por Victor, 2026-12-15). En el teléfono no cambia
  /// nada: la pantalla es más angosta que esto.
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
