import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/delete_album_view_model.dart';
import '../app_router.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_error_text.dart';
import '../widgets/sheet_points.dart';

/// "¿Borrar …?" (HU-05). Si se borra, vuelve a Inicio, que muestra "Álbum
/// borrado".
Future<void> showDeleteAlbumSheet(BuildContext context, Album album) async {
  final deleted = await showAppSheet<bool>(
    context,
    // Mientras espera a la API no se cierra arrastrando (ver PopScope).
    canDragToClose: false,
    builder: (_) => DeleteAlbumSheet(album: album),
  );
  if (deleted == true && context.mounted) context.go(AppRoutes.home);
}

class DeleteAlbumSheet extends ConsumerStatefulWidget {
  const DeleteAlbumSheet({super.key, required this.album});

  final Album album;

  @override
  ConsumerState<DeleteAlbumSheet> createState() => _DeleteAlbumSheetState();
}

class _DeleteAlbumSheetState extends ConsumerState<DeleteAlbumSheet> {
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final navigator = Navigator.of(context);
    final deleted = await ref
        .read(deleteAlbumViewModelProvider.notifier)
        .delete(widget.album);
    if (deleted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(deleteAlbumViewModelProvider);
    final busy = state.isSending;
    final name = widget.album.name;
    final confirmed = confirmsAlbumName(_confirmation.text, name);
    // Mientras espera, ni atrás ni tocar fuera cierran la hoja: no se sabría
    // si se borró.
    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              '¿Borrar “$name”?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 14),
          // Desde A4 dirá cuántas fotos, textos y recuerdos se borran.
          const SheetPoints([
            TextSpan(text: 'Se borra todo lo que tiene.'),
            TextSpan(text: 'No se puede deshacer.'),
          ]),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Escribe el nombre del álbum para confirmar',
            hint: name,
            controller: _confirmation,
            enabled: !busy,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (confirmed && !busy) _delete();
            },
          ),
          FormMessage(state.errorMessage),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Borrar álbum',
            icon: Icons.delete_outline,
            onPressed: confirmed ? _delete : null,
            isLoading: busy,
            isDanger: true,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Cancelar',
            onPressed: busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
