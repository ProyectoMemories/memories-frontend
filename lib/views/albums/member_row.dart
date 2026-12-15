import 'package:flutter/material.dart';

import '../../repositories/members_repository.dart';
import '../theme/app_colors.dart';

/// Una persona en "Miembros" (V4Miembros, HU-13, design.md §11.3): círculo,
/// nombre, @usuario y rol. Nunca el correo (RN-78). Con [onTap], el dueño la
/// toca para cambiar su rol o sacarla, y se ve la flecha "›" (P2 de A3b).
class MemberRow extends StatelessWidget {
  const MemberRow({
    super.key,
    required this.member,
    required this.isMe,
    required this.color,
    this.onTap,
  });

  final AlbumMember member;
  final bool isMe;
  final Color color;
  final VoidCallback? onTap;

  String get _name => isMe ? '${member.fullName} (tú)' : member.fullName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final onTap = this.onTap;
    final role = member.role.label;
    return Semantics(
      container: true,
      button: onTap != null,
      label: '$_name, arroba ${member.username}, $role',
      hint: onTap == null ? null : 'Cambiar el rol o sacar',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            spacing: 10,
            children: [
              CircleAvatar(radius: 20, backgroundColor: color),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '@${member.username}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                role,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
