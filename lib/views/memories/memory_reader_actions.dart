import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Una acción de abajo del visor ("Descargar", "Eliminar").
typedef ReaderAction = ({
  IconData icon,
  String label,
  VoidCallback? onPressed,
  bool isDanger,
  bool isBusy,
});

/// Botones de 58 px sobre fondo oscuro. Con uno solo, va centrado a
/// medio ancho para no estirarse (§3).
class ReaderActions extends StatelessWidget {
  const ReaderActions(this.actions, {super.key});

  final List<ReaderAction> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox(height: 24);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (actions case [final only]) ...[
            const Spacer(),
            Expanded(flex: 2, child: _ActionButton(only)),
            const Spacer(),
          ] else
            for (final (index, action) in actions.indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(child: _ActionButton(action)),
            ],
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton(this.action);

  final ReaderAction action;

  @override
  Widget build(BuildContext context) {
    final color = action.isDanger
        ? AppColors.viewerDanger
        : AppColors.viewerText;
    return Material(
      color: AppColors.viewerSurface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action.onPressed,
        child: Semantics(
          button: true,
          enabled: action.onPressed != null,
          child: SizedBox(
            height: 58,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (action.isBusy)
                  SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: color,
                      semanticsLabel: 'Descargando',
                    ),
                  )
                else
                  Icon(action.icon, size: 22, color: color),
                const SizedBox(height: 4),
                Text(
                  action.label,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(fontWeight: FontWeight.w800, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
