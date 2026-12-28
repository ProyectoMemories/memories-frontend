import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Campo del mockup: etiqueta en mayúsculas arriba y ayuda o error abajo.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.onChanged,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.suffix,
    this.prefix,
    this.maxLength,
    this.showCounter = false,
    this.maxLines = 1,
    this.minLines,
    this.inputFormatters,
    this.style,
    this.counterText,
    this.counterSemantics,
  });

  /// Texto de la etiqueta tal como se lee; se muestra en mayúsculas.
  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  /// Se ve pero no se puede cambiar: por ahora (el correo en Editar perfil,
  /// D83) o por una regla (la hoja "Etiquetas" con 10, RN-75). Fondo
  /// apagado, texto más suave y un candado, con el mismo borde redondo. Es
  /// el aspecto de todo lo bloqueado por una condición. No es lo mismo que
  /// [enabled] en false, que es "espera, se está enviando".
  final bool readOnly;
  final bool obscureText;
  final Widget? suffix;

  /// Ícono al inicio del campo (la lupa de Administración).
  final Widget? prefix;

  /// Largo máximo: no deja escribir más (RN-36 en álbumes).
  final int? maxLength;

  /// Muestra "12/500" bajo el campo; si no, el límite no se ve.
  final bool showCounter;

  /// Más de 1 para textos largos (la descripción del álbum).
  final int maxLines;
  final int? minLines;

  /// Para un tope que no cuenta como [maxLength] (los textos del álbum,
  /// que cuentan como la API).
  final List<TextInputFormatter>? inputFormatters;

  /// Otra letra para lo escrito (la cita de los textos del álbum).
  final TextStyle? style;

  /// Contador propio bajo el campo ("112 / 2000"), en vez del de
  /// [maxLength].
  final String? counterText;

  /// Cómo lee [counterText] el lector de pantalla ("112 de 2000
  /// caracteres"); sin él, lo lee tal cual.
  final String? counterSemantics;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // El lector de pantalla lee la etiqueta desde el campo, no dos veces.
        ExcludeSemantics(
          child: Text(label.toUpperCase(), style: textTheme.labelMedium),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            enabled: enabled,
            readOnly: readOnly,
            // Solo lectura: no recibe el foco ni abre el teclado.
            canRequestFocus: !readOnly,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            onSubmitted: onSubmitted,
            onChanged: onChanged,
            maxLength: maxLength,
            maxLines: maxLines,
            minLines: minLines,
            inputFormatters: inputFormatters,
            style: readOnly
                ? textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary)
                : style ?? textTheme.bodyLarge,
            decoration: InputDecoration(
              fillColor: readOnly ? AppColors.background : null,
              hintText: hint,
              prefixIcon: prefix,
              helperText: helperText,
              errorText: errorText,
              errorMaxLines: 3,
              helperMaxLines: 3,
              counter: counterText != null && counterSemantics != null
                  ? Semantics(
                      label: counterSemantics,
                      excludeSemantics: true,
                      child: Text(counterText!, style: textTheme.bodySmall),
                    )
                  : null,
              counterText: counterSemantics != null
                  ? null
                  : counterText ?? (showCounter ? null : ''),
              suffixIcon: readOnly
                  ? const Icon(
                      Icons.lock_outline,
                      size: 20,
                      color: AppColors.textSecondary,
                      semanticLabel: 'No se puede cambiar',
                    )
                  : suffix,
            ),
          ),
        ),
      ],
    );
  }
}
