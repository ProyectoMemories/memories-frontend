import 'package:flutter/material.dart';

import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';

/// "¿Dejar el texto sin guardar?" (HU-40): sale de "Un texto para el
/// álbum" con algo escrito. true si la persona confirma.
Future<bool> confirmLeaveText(BuildContext context) async =>
    await showAppSheet<bool>(
      context,
      builder: (context) => const LeaveTextSheet(),
    ) ??
    false;

class LeaveTextSheet extends StatelessWidget {
  const LeaveTextSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            '¿Dejar el texto sin guardar?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Lo que escribiste no se guarda.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Salir sin guardar',
          onPressed: () => Navigator.of(context).pop(true),
          isDanger: true,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: 'Seguir escribiendo',
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
