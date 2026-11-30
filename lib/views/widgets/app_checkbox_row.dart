import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Casilla del mockup ("Acepto la política de privacidad"): cuadro de 24 px
/// con el texto al lado, y el error debajo. Toda la fila se puede tocar.
class AppCheckboxRow extends StatelessWidget {
  const AppCheckboxRow({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.errorText,
    this.enabled = true,
    this.link,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;
  final String? errorText;
  final bool enabled;

  /// Parte de [label] que se ve como enlace y abre otra cosa en vez de
  /// marcar la casilla ("política de privacidad" en Registro 2).
  final ({String text, VoidCallback onTap})? link;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          container: true,
          // Con enlace, el texto se reparte en partes: la casilla lleva la
          // frase completa y el enlace queda como nodo propio.
          label: link == null ? null : label,
          checked: value,
          enabled: enabled,
          hint: errorText,
          child: InkWell(
            onTap: enabled ? () => onChanged(!value) : null,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: value ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(7),
                        border: value
                            ? null
                            : Border.all(
                                color: hasError
                                    ? AppColors.danger
                                    : AppColors.border,
                                width: 1.5,
                              ),
                      ),
                      child: value
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: AppColors.onPrimary,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Label(
                      label: label,
                      link: link,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (errorText case final error?)
          Padding(
            padding: const EdgeInsets.only(left: 34),
            child: ExcludeSemantics(
              child: Text(
                error,
                style: textTheme.labelSmall?.copyWith(color: AppColors.danger),
              ),
            ),
          ),
      ],
    );
  }
}

/// El texto de la casilla, con el enlace si lo hay. El enlace es un
/// `TextSpan` con su propio reconocedor: gana sobre el toque de la fila (abrirlo
/// no marca la casilla) y el lector de pantalla lo anuncia como enlace.
class _Label extends StatefulWidget {
  const _Label({required this.label, required this.link, required this.style});

  final String label;
  final ({String text, VoidCallback onTap})? link;
  final TextStyle? style;

  @override
  State<_Label> createState() => _LabelState();
}

class _LabelState extends State<_Label> {
  // Se crea una vez y se libera con el widget; onTap se lee en cada toque.
  late final _recognizer = TapGestureRecognizer()
    ..onTap = () => widget.link?.onTap();

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final link = widget.link;
    final label = widget.label;
    final start = link == null ? -1 : label.indexOf(link.text);
    if (link == null || start < 0) return Text(label, style: widget.style);
    final linkStyle = TextStyle(
      color: AppColors.primary,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.primary,
    );
    // La casilla ya lleva la frase completa como etiqueta (ver
    // AppCheckboxRow): el texto de alrededor no se lee otra vez.
    return Text.rich(
      TextSpan(
        style: widget.style,
        children: [
          TextSpan(text: label.substring(0, start), semanticsLabel: ''),
          TextSpan(text: link.text, style: linkStyle, recognizer: _recognizer),
          TextSpan(
            text: label.substring(start + link.text.length),
            semanticsLabel: '',
          ),
        ],
      ),
    );
  }
}
