import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../view_models/albums/photo_arrangement_view_model.dart';
import '../../view_models/albums/text_arrangement_view_model.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/sheet_points.dart';
import 'arrange_footer.dart' show discardArrangement;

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
          TextSpan(text: 'Las fotos y los textos quedan en el orden de antes.'),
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

/// Salir del álbum con un orden sin guardar pide confirmar. true si se
/// puede salir (y el borrador ya se descartó).
Future<bool> confirmLeaveWithArrangement(
  BuildContext context,
  WidgetRef ref,
  String albumId,
) async {
  final photos = ref.read(photoArrangementProvider(albumId));
  final texts = ref.read(textArrangementProvider(albumId));
  if (photos.isSaving || texts.isSaving) return false;
  if (!photos.isDirty && !texts.isDirty) return true;
  if (!await confirmLeaveArrange(context)) return false;
  if (context.mounted) discardArrangement(ref, albumId);
  return context.mounted;
}
