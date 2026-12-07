import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Botón principal del mockup. Mientras [isLoading] muestra que espera y no
/// acepta otro toque (HU-01).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.isDanger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Ícono antes del texto, como en el mockup ("Desactivar cuenta").
  final IconData? icon;

  /// Fondo rojo para lo que no tiene vuelta atrás ("Eliminar cuenta"), como
  /// el `.danger` del mockup.
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final background = isDanger ? AppColors.danger : AppColors.primary;
    return Semantics(
      label: isLoading ? '$label, cargando' : null,
      excludeSemantics: isLoading,
      button: true,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        // Lo demás (alto, forma, color al presionar) viene del tema. Mientras
        // carga se deshabilita, pero no debe verse gris.
        style: isLoading || isDanger
            ? FilledButton.styleFrom(
                backgroundColor: isDanger ? AppColors.danger : null,
                disabledBackgroundColor: isLoading ? background : null,
                disabledForegroundColor: isLoading ? AppColors.onPrimary : null,
              )
            : null,
        child: isLoading
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.onPrimary,
                ),
              )
            : _ButtonLabel(label: label, icon: icon),
      ),
    );
  }
}

/// Botón con borde del mockup ("Crear cuenta").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Ícono antes del texto, igual que en [PrimaryButton].
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: _ButtonLabel(label: label, icon: icon),
    );
  }
}

/// Texto del botón con su ícono opcional: los dos botones lo arman igual
/// (ícono de 18 px, 8 px antes del texto, mockup).
class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({required this.label, required this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    if (icon == null) return Text(label);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Flexible(child: Text(label)),
      ],
    );
  }
}
