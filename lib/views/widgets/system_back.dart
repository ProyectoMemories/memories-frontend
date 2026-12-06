import 'package:flutter/material.dart';

/// Las pantallas de auth se abren con `go`, así que la pila tiene una sola
/// página: sin esto, el botón atrás de Android cerraría la app. Hace lo mismo
/// que la flecha de la pantalla; con [onBack] null (enviando) no hace nada.
class SystemBack extends StatelessWidget {
  const SystemBack({super.key, required this.onBack, required this.child});

  final VoidCallback? onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack?.call();
      },
      child: child,
    );
  }
}
