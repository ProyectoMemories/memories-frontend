import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import '../theme/app_colors.dart';
import 'account_action_sheet.dart';

/// Tarjeta de una cuenta: nombre, `@usuario · correo` y su estado.
class AccountCard extends StatelessWidget {
  const AccountCard(this.account, {super.key});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tags = [if (account.isSuperuser) 'Superusuario', account.state.label];
    return Semantics(
      button: true,
      label:
          '${account.displayName}, @${account.username}, ${account.email}, '
          '${tags.join(', ')}',
      // excludeSemantics borra la acción del InkWell: se repite aquí para que
      // el lector de pantalla pueda abrir la hoja.
      onTap: () => showAccountActionSheet(context, account),
      excludeSemantics: true,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showAccountActionSheet(context, account),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          account.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '@${account.username} · ${account.email}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          // Igual que en la tarjeta de Perfil.
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 4,
                    children: [
                      if (account.isSuperuser)
                        const _Tag(
                          'Superusuario',
                          color: AppColors.primary,
                          icon: Icons.shield_outlined,
                        ),
                      _Tag(account.state.label, color: _colorOf(account.state)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Color _colorOf(AccountState state) => switch (state) {
    AccountState.suspended => AppColors.danger,
    AccountState.pendingDeletion => AppColors.textSecondary,
    _ => AppColors.primary,
  };
}

/// Etiqueta de estado: texto de 12 px en el color dado, sobre ese color suave.
class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            if (icon != null) Icon(icon, size: 14, color: color),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
