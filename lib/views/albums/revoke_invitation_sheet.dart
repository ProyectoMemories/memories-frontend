import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/invitations_repository.dart';
import '../../view_models/albums/album_invitations_view_model.dart';
import '../widgets/app_buttons.dart';
import '../widgets/form_error_text.dart';
import '../widgets/sheet_points.dart';

/// "¿Anular la invitación a …?" (HU-11): anular no se deshace, así que se
/// confirma como sacar a alguien.
class RevokeInvitationSheet extends ConsumerStatefulWidget {
  const RevokeInvitationSheet({
    super.key,
    required this.albumId,
    required this.invitation,
  });

  final String albumId;
  final Invitation invitation;

  @override
  ConsumerState<RevokeInvitationSheet> createState() =>
      _RevokeInvitationSheetState();
}

class _RevokeInvitationSheetState extends ConsumerState<RevokeInvitationSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _revoke() async {
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await ref
        .read(albumInvitationsProvider(widget.albumId).notifier)
        .revoke(widget.invitation.id);
    if (!mounted) return;
    if (error == null) {
      navigator.pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Mientras espera no se cierra: no se sabría si se anuló.
    return PopScope(
      canPop: !_busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              '¿Anular la invitación a ${widget.invitation.email}?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 14),
          const SheetPoints([
            TextSpan(text: 'El enlace del correo deja de funcionar.'),
            TextSpan(
              text:
                  'Si cambias de idea, puedes volver a invitar a esa persona.',
            ),
          ]),
          FormMessage(_error),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Anular invitación',
            icon: Icons.cancel_outlined,
            onPressed: _revoke,
            isLoading: _busy,
            isDanger: true,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Cancelar',
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
