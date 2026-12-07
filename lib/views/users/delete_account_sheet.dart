import 'package:flutter/material.dart';

import '../../view_models/users/delete_account_view_model.dart';
import 'close_account_sheet.dart';

/// Abre "¿Eliminar tu cuenta?" (HU-04, mockup "Eliminar cuenta").
Future<void> showDeleteAccountSheet(BuildContext context) {
  return showCloseAccountSheet(
    context,
    CloseAccountSheet(
      provider: deleteAccountViewModelProvider,
      title: '¿Eliminar tu cuenta?',
      // Qué pasa al eliminar (RN-14, RN-15).
      points: [
        TextSpan(
          children: [
            const TextSpan(text: 'Tienes '),
            boldSpan('30 días'),
            const TextSpan(
              text: ' para arrepentirte: si inicias sesión antes, se cancela.',
            ),
          ],
        ),
        const TextSpan(
          text:
              'Después se borran tu cuenta y los álbumes de los que eres '
              'dueño, con todo su contenido.',
        ),
        const TextSpan(
          text:
              'Lo que creaste en álbumes de otras personas se queda, como '
              '"usuario eliminado".',
        ),
      ],
      buttonLabel: 'Eliminar cuenta',
      buttonIcon: Icons.delete_outline,
      isDanger: true,
    ),
  );
}
