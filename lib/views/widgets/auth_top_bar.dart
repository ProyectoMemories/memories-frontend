import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Barra superior del registro: flecha atrás, título al centro. Con
/// [isClose], una X ("Cerrar"), como "Nuevo álbum" del mockup.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({
    super.key,
    required this.title,
    required this.onBack,
    this.isClose = false,
  });

  final String title;
  final bool isClose;

  /// null mientras algo se envía: volver dejaría el envío sin respuesta.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: isClose ? 'Cerrar' : 'Volver',
            iconSize: 22,
            constraints: const BoxConstraints.tightFor(width: 46, height: 46),
            icon: Icon(
              isClose ? Icons.close : Icons.chevron_left,
              color: AppColors.textPrimary,
            ),
            onPressed: onBack,
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontSize: 15, color: AppColors.textPrimary),
            ),
          ),
          // Mismo ancho que la flecha, para que el título quede centrado.
          const SizedBox(width: 46),
        ],
      ),
    );
  }
}

/// Barra de progreso de pasos con "PASO N DE M" debajo.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final label = 'Paso $current de $total';
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  for (var step = 1; step <= total; step++) ...[
                    if (step > 1) const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: step <= current
                              ? AppColors.primary
                              : AppColors.progressTrack,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
