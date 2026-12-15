import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/invitations_repository.dart';
import '../../view_models/albums/album_invitations_view_model.dart';
import '../../view_models/albums/album_members_view_model.dart';
import '../../view_models/albums/album_notice.dart';
import '../../view_models/albums/album_view_model.dart';
import '../../view_models/albums/invitation_text.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/form_error_text.dart';
import '../widgets/retry_message.dart';
import 'album_notice_listener.dart';
import 'leave_album_sheet.dart';
import 'members_list.dart';
import 'pending_invitation_card.dart';

/// "Miembros" (V4Miembros, HU-10 a HU-16, design.md §10.3 y §11.3). La ven
/// todos; las pendientes, invitar y tocar a los demás son solo del dueño,
/// y "Salir del álbum" solo de editores y lectores (RN-05, RN-70).
class AlbumMembersView extends ConsumerWidget {
  const AlbumMembersView({super.key, required this.albumId});

  final String albumId;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.album(albumId));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumState = ref.watch(albumProvider(albumId));
    final membersState = ref.watch(albumMembersProvider(albumId));
    final album = albumState.value;
    final isOwner = album?.isOwner ?? false;
    // A editores y lectores la API les niega las pendientes (403): ni se piden.
    final pendingState = isOwner
        ? ref.watch(albumInvitationsProvider(albumId))
        : const AsyncData<List<Invitation>?>([]);
    final members = membersState.value;
    final pending = pendingState.value;
    final gone =
        (albumState.hasValue && album == null) ||
        (membersState.hasValue && members == null) ||
        (pendingState.hasValue && pending == null);
    final ready = album != null && members != null && pending != null;
    final full =
        ready && isAlbumFull(albumPeopleCount(members.length, pending.length));
    return AlbumNoticeListener(
      place: AlbumNoticePlace.members,
      child: AuthFormScaffold(
        barTitle: 'Miembros',
        onBack: () => _back(context),
        footer: _Footer(album: album, gone: gone, full: full),
        children: [
          if (gone)
            const FormErrorText('Este álbum ya no está disponible.')
          else if (ready) ...[
            MembersList(
              albumId: albumId,
              album: album,
              members: members,
              pendingCount: pending.length,
            ),
            if (pending.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.betweenSections),
              _PendingList(albumId: albumId, invitations: pending),
            ],
            const SizedBox(height: AppSpacing.betweenSections),
            if (full) ...[
              Text(
                'El álbum ya tiene $maxPeoplePerAlbum personas. Anula una '
                'invitación o saca a alguien para invitar a otra.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
            ],
            Text(
              'Editor: sube fotos y textos y genera recuerdos. Lector: solo '
              've y descarga.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ] else if (albumState.hasError ||
              membersState.hasError ||
              pendingState.hasError)
            RetryMessage(
              message: 'No pudimos cargar los miembros.',
              onRetry: () {
                ref.invalidate(albumProvider(albumId));
                ref.invalidate(albumMembersProvider(albumId));
                ref.invalidate(albumInvitationsProvider(albumId));
              },
            )
          else
            const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Cargando los miembros',
              ),
            ),
        ],
      ),
    );
  }
}

/// Dueño: "Invitar al álbum" (desactivado con 10 personas, P3). Editor o
/// lector: "Salir del álbum". Sin álbum: "Volver a Inicio".
class _Footer extends StatelessWidget {
  const _Footer({required this.album, required this.gone, required this.full});

  final Album? album;
  final bool gone;
  final bool full;

  @override
  Widget build(BuildContext context) {
    final album = this.album;
    if (gone) {
      return PrimaryButton(
        label: 'Volver a Inicio',
        onPressed: () => context.go(AppRoutes.home),
      );
    }
    // Mientras carga el álbum no se sabe el rol: nada de "Invitar" a un
    // lector ni de "Salir" al dueño.
    if (album == null) return const SizedBox.shrink();
    if (!album.isOwner) {
      return PrimaryButton(
        label: 'Salir del álbum',
        icon: Icons.logout,
        isDanger: true,
        onPressed: () => showLeaveAlbumSheet(context, album),
      );
    }
    return PrimaryButton(
      label: 'Invitar al álbum',
      icon: Icons.add,
      onPressed: full
          ? null
          : () => context.push(AppRoutes.inviteToAlbum(album.id)),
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
