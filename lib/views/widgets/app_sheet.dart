import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Abre una hoja inferior con la forma única de la app: fondo y esquinas del
/// tema (`bottomSheetTheme`) y, arriba, la barrita y el relleno del mockup
/// (12 px arriba, barrita de 42 × 5, 14 px hasta el contenido, 20 px a los
/// lados y 26 abajo). Devuelve lo que la hoja entregue al cerrarse.
///
/// Con [canDragToClose] en false la hoja no se cierra arrastrándola: para las
/// que esperan una respuesta de la API (el atrás y tocar fuera los controla
/// la propia hoja con `PopScope`). La barrita se ve igual en las dos.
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
          12,
          20,
          26 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 14),
            builder(context),
          ],
        ),
      ),
    ),
  );
}

/// La barrita de arriba de las hojas. Es decoración: el lector de pantalla la
/// salta.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Center(
        child: Container(
          width: 42,
          height: 5,
          decoration: BoxDecoration(
            color: AppColors.sheetHandle,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}
