import 'package:flutter/material.dart';

import '../../view_models/users/deactivate_account_view_model.dart';
import 'close_account_sheet.dart';

/// Abre "¿Desactivar tu cuenta?" (HU-03, mockup "Desactivar cuenta").
Future<void> showDeactivateAccountSheet(BuildContext context) {
  return showCloseAccountSheet(
    context,
    CloseAccountSheet(
      provider: deactivateAccountViewModelProvider,
      title: '¿Desactivar tu cuenta?',
      // Qué pasa al desactivar (RN-68), como en el mockup.
      points: [
        const TextSpan(
          text: 'No podrás usar la app hasta que vuelvas a iniciar sesión.',
        ),
        TextSpan(
          children: [
            const TextSpan(text: 'Tus fotos, textos y recuerdos '),
            boldSpan('siguen visibles'),
            const TextSpan(text: ' para los miembros de tus álbumes.'),
          ],
        ),
        const TextSpan(text: 'Para reactivarla, solo inicia sesión.'),
      ],
      buttonLabel: 'Desactivar cuenta',
      buttonIcon: Icons.dark_mode_outlined,
    ),
  );
}
