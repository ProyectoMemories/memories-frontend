import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/invitations_repository.dart';
import '../../view_models/albums/invitation_text.dart';
import '../../view_models/auth/register_view_model.dart' show todayProvider;
import '../theme/app_colors.dart';
import '../widgets/app_sheet.dart';
import 'revoke_invitation_sheet.dart';

/// Una invitación pendiente en "Miembros" (V4Miembros, HU-11): correo, rol,
/// cuánto falta y "Anular", que pide confirmar.
class PendingInvitationCard extends ConsumerWidget {
  const PendingInvitationCard({
    super.key,
    required this.albumId,
    required this.invitation,
  });

  final String albumId;
  final Invitation invitation;

  Future<void> _confirmRevoke(BuildContext context) => showAppSheet<void>(
    context,
    canDragToClose: false,
    builder: (_) =>
        RevokeInvitationSheet(albumId: albumId, invitation: invitation),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final now = ref.watch(todayProvider)();
    final role = invitation.role.label;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: 10,
        children: [
          const Icon(Icons.mail_outline, size: 20, color: AppColors.primary),
          Expanded(
            child: Semantics(
              label:
                  '${invitation.email}, ${role.toLowerCase()}, '
                  '${expiresInSpokenText(invitation.expiresAt, now).toLowerCase()}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${invitation.email} · $role',
                    style: textTheme.titleSmall?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    expiresInText(invitation.expiresAt, now),
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'Anular la invitación a ${invitation.email}',
            // excludeSemantics borra la acción del chip: se repite aquí.
            onTap: () => _confirmRevoke(context),
            excludeSemantics: true,
            child: ActionChip(
              label: const Text('Anular'),
              labelStyle: textTheme.labelMedium?.copyWith(
                color: AppColors.danger,
              ),
              backgroundColor: AppColors.iconTile,
              side: BorderSide.none,
              shape: const StadiumBorder(),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onPressed: () => _confirmRevoke(context),
            ),
          ),
        ],
      ),
    );
  }
}
