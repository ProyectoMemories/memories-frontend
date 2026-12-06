import 'package:flutter/material.dart';

import 'form_error_text.dart';

/// Algo no se pudo cargar: el mensaje y "Reintentar". Con [inline], en una
/// fila dentro de una tarjeta (cabecera de Perfil); si no, centrado y en el
/// color de error, ocupando la pantalla (Política de privacidad).
class RetryMessage extends StatelessWidget {
  const RetryMessage({
    super.key,
    required this.message,
    required this.onRetry,
    this.inline = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final button = TextButton(
      onPressed: onRetry,
      style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
      child: const Text('Reintentar'),
    );
    if (inline) {
      return Row(
        children: [
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(width: 8),
          button,
        ],
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [FormErrorText(message), const SizedBox(height: 8), button],
        ),
      ),
    );
  }
}
