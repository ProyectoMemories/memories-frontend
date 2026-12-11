import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/invitations_repository.dart';
import '../../view_models/albums/album_invitations_view_model.dart';
import '../../view_models/albums/album_notice.dart';
import '../../view_models/albums/album_view_model.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/form_error_text.dart';
import '../widgets/retry_message.dart';
import 'album_card.dart';
import 'album_notice_listener.dart';
import 'pending_invitation_card.dart';

/// "Miembros" del dueño (V4Miembros, HU-10, HU-11, design.md §10.3). En A3
/// solo está su fila y las invitaciones pendientes; la lista de miembros
/// llega con A3b.
class AlbumMembersView extends ConsumerWidget {
  const AlbumMembersView({super.key, required this.albumId});

  final String albumId;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.album(albumId));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumInvitationsProvider(albumId));
    final gone = state.hasValue && state.value == null;
    return AlbumNoticeListener(
      place: AlbumNoticePlace.members,
      child: AuthFormScaffold(
        barTitle: 'Miembros',
        onBack: () => _back(context),
        footer: gone
            ? PrimaryButton(
                label: 'Volver a Inicio',
                onPressed: () => context.go(AppRoutes.home),
              )
            : PrimaryButton(
                label: 'Invitar al álbum',
                icon: Icons.add,
                onPressed: state.hasValue
                    ? () => context.push(AppRoutes.inviteToAlbum(albumId))
                    : null,
              ),
        children: switch (state) {
          AsyncValue(:final value?) => [
            _OwnerRow(albumId: albumId),
            if (value.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.betweenSections),
              _PendingList(albumId: albumId, invitations: value),
            ],
            const SizedBox(height: AppSpacing.betweenSections),
            Text(
              'Editor: sube fotos y textos y genera recuerdos. Lector: solo '
              've y descarga.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          AsyncLoading() => const [
            Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Cargando los miembros',
              ),
            ),
          ],
          AsyncData() => const [
            FormErrorText('Este álbum ya no está disponible.'),
          ],
          _ => [
            RetryMessage(
              message: 'No pudimos cargar los miembros.',
              onRetry: ref
                  .read(albumInvitationsProvider(albumId).notifier)
                  .reload,
            ),
          ],
        },
      ),
    );
  }
}

/// Mi fila de dueño (V4Miembros): círculo del color del álbum, mi nombre y
/// "Dueño".
class _OwnerRow extends ConsumerWidget {
  const _OwnerRow({required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final album = ref.watch(albumProvider(albumId)).value;
    final profile = ref.watch(myProfileProvider).value;
    final name = profile == null
        ? 'Tú'
        : '${profile.firstName} ${profile.paternalSurname} (tú)';
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 62),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          spacing: 10,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: album == null
                  ? AppColors.avatar
                  : albumCoverColor(album.category),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text('Creaste el álbum', style: textTheme.bodySmall),
                ],
              ),
            ),
            Text(
              'Dueño',
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingList extends StatelessWidget {
  const _PendingList({required this.albumId, required this.invitations});

  final String albumId;
  final List<Invitation> invitations;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Semantics(
          header: true,
          child: Text(
            'INVITACIONES PENDIENTES',
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
        for (final invitation in invitations)
          PendingInvitationCard(albumId: albumId, invitation: invitation),
      ],
    );
  }
}
