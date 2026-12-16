import 'package:flutter/material.dart';

import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/sheet_points.dart';

/// "¿Dejar de subir?" (HU-17): sale de "Subir fotos" a la mitad. true si
/// la persona confirma.
Future<bool> confirmLeaveUpload(BuildContext context) async =>
    await showAppSheet<bool>(
      context,
      builder: (context) => const LeaveUploadSheet(),
    ) ??
    false;

class LeaveUploadSheet extends StatelessWidget {
  const LeaveUploadSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            '¿Dejar de subir?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 14),
        const SheetPoints([
          TextSpan(text: 'Las que ya subiste se quedan en el álbum.'),
          TextSpan(text: 'Las que faltan no se suben.'),
        ]),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Dejar de subir',
          onPressed: () => Navigator.of(context).pop(true),
          isDanger: true,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: 'Seguir subiendo',
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
