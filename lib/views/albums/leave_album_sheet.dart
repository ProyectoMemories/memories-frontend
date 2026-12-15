import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/leave_album_view_model.dart';
import '../app_router.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/form_error_text.dart';
import '../widgets/sheet_points.dart';

/// "¿Salir de …?" (HU-16, RN-70). Si sale, vuelve a Inicio, que muestra
/// "Saliste de …".
Future<void> showLeaveAlbumSheet(BuildContext context, Album album) async {
  final left = await showAppSheet<bool>(
    context,
    canDragToClose: false,
    builder: (_) => LeaveAlbumSheet(album: album),
  );
  if (left == true && context.mounted) context.go(AppRoutes.home);
}

class LeaveAlbumSheet extends ConsumerWidget {
  const LeaveAlbumSheet({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(leaveAlbumViewModelProvider);
    final busy = state.isSending;
    Future<void> leave() async {
      final navigator = Navigator.of(context);
      final left = await ref
          .read(leaveAlbumViewModelProvider.notifier)
          .leave(album);
      if (left) navigator.pop(true);
    }

    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              '¿Salir de “${album.name}”?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 14),
          const SheetPoints([
            TextSpan(text: 'Perderás el acceso al álbum.'),
            TextSpan(
              text:
                  'Lo que subiste se queda; si quieres borrar algo, hazlo '
                  'antes de salir.',
            ),
          ]),
          FormMessage(state.errorMessage),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Salir del álbum',
            icon: Icons.logout,
            onPressed: leave,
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
