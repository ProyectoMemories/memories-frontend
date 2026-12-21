import 'package:flutter/material.dart';

import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/sheet_points.dart';

/// "¿Descartar el orden nuevo?" (HU-30): sale del álbum sin guardar lo que
/// se movió. true si la persona confirma.
Future<bool> confirmLeaveArrange(BuildContext context) async =>
    await showAppSheet<bool>(
      context,
      builder: (context) => const LeaveArrangeSheet(),
    ) ??
    false;

class LeaveArrangeSheet extends StatelessWidget {
  const LeaveArrangeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            '¿Descartar el orden nuevo?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 14),
        const SheetPoints([
          TextSpan(text: 'Las fotos quedan en el orden de antes.'),
        ]),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Descartar',
          onPressed: () => Navigator.of(context).pop(true),
          isDanger: true,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: 'Seguir ordenando',
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
