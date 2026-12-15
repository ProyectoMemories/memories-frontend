import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/album.dart';
import '../../repositories/members_repository.dart';
import '../../view_models/albums/album_members_view_model.dart';
import '../widgets/app_sheet.dart';
import '../widgets/option_row.dart';
import 'remove_member_sheet.dart';

/// Hoja del dueño al tocar a un miembro (HU-14, HU-15, P2 de A3b): cambiar
/// su rol, que no pide confirmar, o sacarlo, que sí.
Future<void> showMemberOptionsSheet(
  BuildContext context,
  WidgetRef ref,
  String albumId,
  AlbumMember member,
) async {
  final choice = await showAppSheet<_Choice>(
    context,
    builder: (_) => _MemberOptions(member),
  );
  if (!context.mounted) return;
  switch (choice) {
    case _Choice.switchRole:
      await ref
          .read(albumMembersProvider(albumId).notifier)
          .changeRole(member, _otherRole(member.role));
    case _Choice.remove:
      await showAppSheet<void>(
        context,
        canDragToClose: false,
        builder: (_) => RemoveMemberSheet(albumId: albumId, member: member),
      );
    case null:
      break;
  }
}

enum _Choice { switchRole, remove }

AlbumRole _otherRole(AlbumRole role) =>
    role == AlbumRole.editor ? AlbumRole.viewer : AlbumRole.editor;

class _MemberOptions extends StatelessWidget {
  const _MemberOptions(this.member);

  final AlbumMember member;

  @override
  Widget build(BuildContext context) {
    void choose(_Choice choice) => Navigator.of(context).pop(choice);
    final textTheme = Theme.of(context).textTheme;
    final next = _otherRole(member.role);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(member.fullName, style: textTheme.titleLarge),
        ),
        Text('@${member.username}', style: textTheme.bodySmall),
        const SizedBox(height: 8),
        OptionRow(
          icon: Icons.swap_horiz,
          label: 'Hacer ${next.label.toLowerCase()}',
          subtitle: next == AlbumRole.viewer
              ? 'Solo podrá ver y descargar'
              : 'Podrá subir fotos y textos y generar recuerdos',
          onTap: () => choose(_Choice.switchRole),
        ),
        const Divider(height: 1, indent: 52),
        OptionRow(
          icon: Icons.person_remove_outlined,
          label: 'Sacar del álbum',
          subtitle: 'Pierde el acceso; lo que subió se queda',
          isDanger: true,
          onTap: () => choose(_Choice.remove),
        ),
      ],
    );
  }
}
