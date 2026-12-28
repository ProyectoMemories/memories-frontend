import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/descriptions_repository.dart';
import '../app_router.dart';
import '../widgets/app_sheet.dart';
import '../widgets/option_row.dart';
import 'delete_text_sheet.dart';

/// Hoja al tocar un texto suelto (P5): "Corregir texto" si lo escribí yo
/// (RN-90) y "Borrar texto" si puedo (RN-54). Lo dicen `canChange` y
/// `canDelete`, que calcula la API.
Future<void> showTextOptionsSheet(
  BuildContext context,
  String albumId,
  Description text,
) async {
  final choice = await showAppSheet<_Choice>(
    context,
    builder: (_) => _TextOptions(text),
  );
  if (!context.mounted) return;
  switch (choice) {
    case _Choice.change:
      await context.push(AppRoutes.editText(albumId, text.id));
    case _Choice.delete:
      await showDeleteTextSheet(context, albumId: albumId, text: text);
    case null:
      break;
  }
}

enum _Choice { change, delete }

class _TextOptions extends StatelessWidget {
  const _TextOptions(this.text);

  final Description text;

  @override
  Widget build(BuildContext context) {
    void choose(_Choice choice) => Navigator.of(context).pop(choice);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Texto suelto',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        if (text.canChange)
          OptionRow(
            icon: Icons.edit_outlined,
            label: 'Corregir texto',
            subtitle: 'Solo tú puedes cambiar lo que escribiste',
            onTap: () => choose(_Choice.change),
          ),
        if (text.canChange && text.canDelete)
          const Divider(height: 1, indent: 52),
        if (text.canDelete)
          OptionRow(
            icon: Icons.delete_outline,
            label: 'Borrar texto',
            subtitle: 'Se borra para todos los miembros',
            isDanger: true,
            onTap: () => choose(_Choice.delete),
          ),
      ],
    );
  }
}
