import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/admin_repository.dart';
import '../../view_models/users/account_action_view_model.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_toast.dart';
import '../widgets/form_error_text.dart';

/// Abre la hoja de una cuenta de Administración (HU-09 de users,
/// design.md §11). Si sale bien, se cierra y muestra el aviso.
Future<void> showAccountActionSheet(
  BuildContext context,
  Account account,
) async {
  final notice = await showAppSheet<String>(
    context,
    // Mientras espera a la API no se cierra arrastrando (ver PopScope).
    canDragToClose: false,
    builder: (context) => AccountActionSheet(account: account),
  );
  // El aviso va en la pantalla de abajo, que sigue después de cerrar.
  if (notice != null && context.mounted) showAppToast(context, notice);
}

class AccountActionSheet extends ConsumerWidget {
  const AccountActionSheet({super.key, required this.account});

  final Account account;

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    final notice = await ref
        .read(accountActionViewModelProvider.notifier)
        .submit(account);
    if (notice != null) navigator.pop(notice);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountActionViewModelProvider);
    final busy = state.isSending;
    final content = _contentFor(account);
    final textTheme = Theme.of(context).textTheme;
    // Mientras espera, ni atrás ni tocar fuera cierran la hoja: no se sabría
    // si la API alcanzó a hacerlo.
    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(content.title, style: textTheme.titleLarge),
          ),
          const SizedBox(height: 4),
          Text(
            '${account.displayName} · ${account.email}',
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          for (final point in content.points)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(child: Text('•  ')),
                  Expanded(child: Text(point, style: textTheme.bodyMedium)),
                ],
              ),
            ),
          FormMessage(state.errorMessage),
          const SizedBox(height: 18),
          if (content.action case final action?) ...[
            PrimaryButton(
              label: action.label,
              icon: action.icon,
              onPressed: () => _submit(context, ref),
              isLoading: busy,
              isDanger: action.isDanger,
            ),
            const SizedBox(height: 12),
          ],
          SecondaryButton(
            label: content.action == null ? 'Cerrar' : 'Cancelar',
            onPressed: busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  static _SheetContent _contentFor(Account account) {
    final name = '@${account.username}';
    if (account.isSuperuser) {
      return _SheetContent(
        title: '$name es superusuario',
        points: const ['El rol de superusuario se quita en superusers.json.'],
      );
    }
    return switch (account.state) {
      AccountState.pendingDeletion => _SheetContent(
        title: 'La cuenta de $name se eliminará',
        points: const ['Se eliminará sola: no se puede suspender.'],
      ),
      AccountState.suspended => _SheetContent(
        title: '¿Levantar la suspensión de $name?',
        points: const [
          'Podrá volver a iniciar sesión con su contraseña.',
          'No le enviamos correo.',
        ],
        action: (
          label: 'Levantar suspensión',
          icon: Icons.lock_open_outlined,
          isDanger: false,
        ),
      ),
      _ => _SheetContent(
        title: '¿Suspender a $name?',
        points: const [
          'No podrá iniciar sesión mientras dure.',
          'Se cierran todas sus sesiones.',
          'Le avisamos por correo.',
        ],
        action: (label: 'Suspender cuenta', icon: Icons.block, isDanger: true),
      ),
    };
  }
}

typedef _SheetAction = ({String label, IconData icon, bool isDanger});

class _SheetContent {
  const _SheetContent({required this.title, required this.points, this.action});

  final String title;
  final List<String> points;

  /// null: la hoja solo explica y tiene "Cerrar".
  final _SheetAction? action;
}
