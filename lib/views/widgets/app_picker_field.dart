import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Campo que se toca para elegir algo en una hoja, con el estilo de los
/// campos del mockup (52 px, radio 14, borde 1.5): la etiqueta arriba, el
/// valor (o [placeholder]) y un ícono. Lo usan la fecha de nacimiento, la
/// del álbum y la de una foto.
class AppPickerField extends StatelessWidget {
  const AppPickerField({
    super.key,
    required this.label,
    required this.valueText,
    required this.placeholder,
    required this.icon,
    required this.onTap,
    this.helperText,
    this.helperIcon,
    this.errorText,
  });

  final String label;

  /// null si todavía no se eligió nada: se ve [placeholder].
  final String? valueText;
  final String placeholder;
  final IconData icon;

  /// null: desactivado.
  final VoidCallback? onTap;
  final String? helperText;

  /// Ícono de 14 px antes de [helperText] ("Desde la foto"); no va con un
  /// error.
  final IconData? helperIcon;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final current = valueText;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(label.toUpperCase(), style: textTheme.labelMedium),
        ),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: label,
          value: current ?? 'Sin elegir',
          // El texto de ayuda se lee con el campo ("…, Desde la foto").
          hint: errorText ?? helperText,
          child: ExcludeSemantics(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: hasError ? AppColors.danger : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        current ?? placeholder,
                        style: textTheme.bodyLarge?.copyWith(
                          color: current == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Icon(icon, size: 18, color: AppColors.textPrimary),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (errorText ?? helperText case final text?) ...[
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: Row(
              children: [
                if (helperIcon case final icon? when !hasError) ...[
                  Icon(icon, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    text,
                    style: textTheme.labelSmall?.copyWith(
                      color: hasError
                          ? AppColors.danger
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
