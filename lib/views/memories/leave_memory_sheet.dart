import 'package:flutter/material.dart';

import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/sheet_points.dart';

/// "¿Salir sin generar?" (P8): cierra "Generar recuerdo" con algo elegido.
/// true si la persona confirma.
Future<bool> confirmLeaveMemory(BuildContext context) async =>
    await showAppSheet<bool>(
      context,
      builder: (context) => const LeaveMemorySheet(),
    ) ??
    false;

class LeaveMemorySheet extends StatelessWidget {
  const LeaveMemorySheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            '¿Salir sin generar?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 14),
        const SheetPoints([TextSpan(text: 'Lo que elegiste no se guarda.')]),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Salir',
          onPressed: () => Navigator.of(context).pop(true),
          isDanger: true,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: 'Seguir eligiendo',
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
