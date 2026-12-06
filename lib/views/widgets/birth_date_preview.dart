import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Línea bajo la fecha elegida; [warning] la pinta como aviso.
typedef DateNote = ({String text, bool warning});

/// La fecha en grande y su nota; antes de elegir, cómo hacerlo.
class BirthDatePreview extends StatelessWidget {
  const BirthDatePreview({super.key, required this.text, required this.note});

  final String? text;
  final DateNote? note;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final text = this.text;
    final note = this.note;
    return ConstrainedBox(
      // Mismo alto con y sin fecha: las ruedas no saltan al elegir.
      constraints: const BoxConstraints(minHeight: 76),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (text == null)
            Text(
              'Mueve las ruedas para elegir tu fecha.',
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            )
          else ...[
            Text(
              text,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (note != null) ...[
              const SizedBox(height: 6),
              // Se anuncia al cambiar: el aviso de menor de 14 no pasa
              // desapercibido para el lector de pantalla.
              Semantics(
                liveRegion: true,
                child: Text(
                  note.text,
                  style: textTheme.labelLarge?.copyWith(
                    fontSize: 14,
                    color: note.warning ? AppColors.danger : AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
