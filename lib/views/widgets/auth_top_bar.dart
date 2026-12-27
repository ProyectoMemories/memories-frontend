import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Botón de la derecha de [AuthTopBar] ("Miembros del álbum", "Más
/// opciones del álbum"): la barra le pone el mismo tamaño y color que a la
/// flecha.
typedef TopBarAction = ({
  IconData icon,
  String tooltip,
  VoidCallback onPressed,
});

/// Barra superior de las pantallas: flecha atrás, título al centro y, si
/// hay, botones a la derecha. Con [isClose], una X ("Cerrar"), como "Nuevo
/// álbum" del mockup. Es la misma en el registro, el álbum y la foto, para
/// que la flecha quede igual en todas.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({
    super.key,
    required this.title,
    required this.onBack,
    this.isClose = false,
    this.actions = const [],
  });

  final String title;
  final bool isClose;
  final List<TopBarAction> actions;

  /// null mientras algo se envía: volver dejaría el envío sin respuesta.
  final VoidCallback? onBack;

  static const _button = BoxConstraints.tightFor(width: 46, height: 46);

  static Widget _iconButton(
    IconData icon,
    String tooltip,
    VoidCallback? onPressed,
  ) => IconButton(
    tooltip: tooltip,
    constraints: _button,
    icon: Icon(icon, color: AppColors.textPrimary),
    onPressed: onPressed,
  );

  @override
  Widget build(BuildContext context) {
    // Lo que sobra a la derecha se repite vacío a la izquierda, para que el
    // título quede centrado.
    final extra = actions.isEmpty ? 0.0 : (actions.length - 1) * 46.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          _iconButton(
            isClose ? Icons.close : Icons.chevron_left,
            isClose ? 'Cerrar' : 'Volver',
            onBack,
          ),
          SizedBox(width: extra),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              // Un nombre de álbum largo no debe agrandar la barra.
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontSize: 15, color: AppColors.textPrimary),
            ),
          ),
          if (actions.isEmpty) const SizedBox(width: 46),
          for (final action in actions)
            _iconButton(action.icon, action.tooltip, action.onPressed),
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
