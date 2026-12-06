import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../view_models/form_status.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';

/// Si [status] tiene errores en sus campos, se lo avisa al lector de
/// pantalla (ver [announceFieldErrors]).
void announceIfFieldErrors(BuildContext context, FormStatus status) {
  if (status.hasFieldErrors) announceFieldErrors(context);
}

/// Avisa al lector de pantalla que hay campos con error: los mensajes bajo
/// cada campo no se anuncian solos.
void announceFieldErrors(BuildContext context) {
  SemanticsService.sendAnnouncement(
    View.of(context),
    'Revisa los campos marcados.',
    Directionality.of(context),
  );
}

/// Error de un envío que no es de un campo. `liveRegion` hace que el lector
/// de pantalla lo anuncie apenas aparece; anuncia [announcement] (si se da)
/// y no el texto visible, que en la cuenta regresiva cambia cada segundo.
class FormErrorText extends StatelessWidget {
  const FormErrorText(this.message, {super.key, this.announcement});

  final String message;
  final String? announcement;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: announcement ?? message,
      child: ExcludeSemantics(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: AppColors.danger),
        ),
      ),
    );
  }
}

/// El error general de un formulario con su espacio arriba, o nada si no
/// hay error. Va al final de los campos, antes del botón.
class FormMessage extends StatelessWidget {
  const FormMessage(this.message, {super.key, this.announcement});

  final String? message;

  /// Ver [FormErrorText.announcement].
  final String? announcement;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.beforeMessage),
      child: FormErrorText(message, announcement: announcement),
    );
  }
}
