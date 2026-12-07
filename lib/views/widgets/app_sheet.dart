import 'package:flutter/material.dart';

/// Abre una hoja inferior con la forma única de la app (fondo, esquinas y
/// barrita del tema, `bottomSheetTheme`) y su relleno del mockup. Devuelve lo
/// que la hoja entregue al cerrarse.
///
/// Con [canDragToClose] en false la hoja no se cierra arrastrándola: para las
/// que esperan una respuesta de la API (el atrás y tocar fuera los controla
/// la propia hoja con `PopScope`).
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool canDragToClose = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    enableDrag: canDragToClose,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        // Sube con el teclado para que el campo y los botones se vean.
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          26 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: builder(context),
      ),
    ),
  );
}
