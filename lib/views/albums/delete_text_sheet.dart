import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/photo.dart';
import '../../view_models/albums/delete_text_view_model.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/form_error_text.dart';
import '../widgets/sheet_points.dart';

/// "¿Borrar este texto?" (HU-44). [photo] si es el texto de una foto. true
/// si se borró.
Future<bool> showDeleteTextSheet(
  BuildContext context, {
  required String albumId,
  required Description text,
  Photo? photo,
}) async =>
    await showAppSheet<bool>(
      context,
      canDragToClose: false,
      builder: (_) =>
          DeleteTextSheet(albumId: albumId, text: text, photo: photo),
    ) ??
    false;

class DeleteTextSheet extends ConsumerWidget {
  const DeleteTextSheet({
    super.key,
    required this.albumId,
    required this.text,
    this.photo,
  });

  final String albumId;
  final Description text;
  final Photo? photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deleteTextProvider);
    final busy = state.isSending;
    Future<void> delete() async {
      final navigator = Navigator.of(context);
      final deleted = await ref
          .read(deleteTextProvider.notifier)
          .delete(albumId, text, photo: photo);
      if (deleted) navigator.pop(true);
    }

    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              '¿Borrar este texto?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 14),
          const SheetPoints([
            TextSpan(text: 'Se borra para todos los miembros del álbum.'),
            TextSpan(text: 'Los recuerdos que ya lo usan no cambian.'),
            TextSpan(text: 'No se puede deshacer.'),
          ]),
          FormMessage(state.errorMessage),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Borrar texto',
            icon: Icons.delete_outline,
            onPressed: delete,
            isLoading: busy,
            isDanger: true,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Cancelar',
            onPressed: busy ? null : () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
