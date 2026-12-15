import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../repositories/members_repository.dart';
import '../../view_models/albums/invitation_text.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../theme/app_colors.dart';
import 'album_card.dart';
import 'member_options_sheet.dart';
import 'member_row.dart';

/// "PERSONAS" y una fila por persona (HU-13). El dueño ve cuántas hay de 10
/// (P3 de A3b) y puede tocar a los demás (P2).
class MembersList extends ConsumerWidget {
  const MembersList({
    super.key,
    required this.albumId,
    required this.album,
    required this.members,
    required this.pendingCount,
  });

  final String albumId;
  final Album album;
  final List<AlbumMember> members;
  final int pendingCount;

  String get _label => album.isOwner
      ? 'PERSONAS · ${albumPeopleCount(members.length, pendingCount)} DE '
            '$maxPeoplePerAlbum'
      : 'PERSONAS';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(myProfileProvider).value?.username;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(_label, style: Theme.of(context).textTheme.labelMedium),
        ),
        const SizedBox(height: 4),
        for (final member in members)
          MemberRow(
            member: member,
            isMe: member.username == me,
            color: member.isOwner
                ? albumCoverColor(album.category)
                : AppColors.avatar,
            onTap: album.isOwner && !member.isOwner
                ? () => showMemberOptionsSheet(context, ref, albumId, member)
                : null,
          ),
      ],
    );
  }
}
