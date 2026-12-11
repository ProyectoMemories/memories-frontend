import 'package:flutter/material.dart';

import 'retry_message.dart';

/// "Cargar más" al final de una lista por páginas (Administración, Inicio).
/// Mientras carga, un indicador; si falló, [failedMessage] y "Reintentar".
class LoadMore extends StatelessWidget {
  const LoadMore({
    super.key,
    required this.hasMore,
    required this.isLoading,
    required this.failed,
    required this.onLoadMore,
    required this.loadingLabel,
    required this.failedMessage,
  });

  final bool hasMore;
  final bool isLoading;
  final bool failed;
  final VoidCallback onLoadMore;

  /// Para el lector de pantalla: "Cargando más cuentas".
  final String loadingLabel;
  final String failedMessage;

  @override
  Widget build(BuildContext context) {
    if (!hasMore) return const SizedBox.shrink();
    if (isLoading) {
      return Center(
        child: SizedBox.square(
          dimension: 44,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: loadingLabel,
            ),
          ),
        ),
      );
    }
    if (failed) {
      return RetryMessage(
        message: failedMessage,
        onRetry: onLoadMore,
        inline: true,
      );
    }
    return Center(
      child: TextButton(
        onPressed: onLoadMore,
        style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
        child: const Text('Cargar más'),
      ),
    );
  }
}
