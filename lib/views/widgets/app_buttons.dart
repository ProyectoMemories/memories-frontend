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
    this.loadingLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Texto junto al indicador mientras carga, cuando hay avance que contar
  /// ("Subiendo 2 de 3…"). Sin él, solo el indicador.
  final String? loadingLabel;

  /// Ícono antes del texto, como en el mockup ("Desactivar cuenta").
  final IconData? icon;

  /// Fondo rojo para lo que no tiene vuelta atrás ("Eliminar cuenta"), como
  /// el `.danger` del mockup.
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final background = isDanger ? AppColors.danger : AppColors.primary;
    final loadingLabel = this.loadingLabel;
    return Semantics(
      label: isLoading ? loadingLabel ?? '$label, cargando' : null,
      excludeSemantics: isLoading,
      // Un avance que cambia ("Subiendo 2 de 3…") se anuncia solo.
      liveRegion: isLoading && loadingLabel != null,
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
        child: switch ((isLoading, loadingLabel)) {
          (false, _) => _ButtonLabel(label: label, icon: icon),
          (true, null) => const _Spinner(),
          (true, final text?) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _Spinner(size: 18),
              const SizedBox(width: 10),
              Flexible(child: Text(text)),
            ],
          ),
        },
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
    this.isDanger = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Ícono antes del texto, igual que en [PrimaryButton].
  final IconData? icon;

  /// Borde y texto rojos ("Borrar" en una foto, V4Foto).
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: isDanger && onPressed != null
          ? OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger, width: 2),
            )
          : null,
      child: _ButtonLabel(label: label, icon: icon),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: const CircularProgressIndicator(
        strokeWidth: 2.5,
        color: AppColors.onPrimary,
      ),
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
