import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/admin_repository.dart';
import '../../view_models/users/account_action_view_model.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_toast.dart';
import '../widgets/form_error_text.dart';
import '../widgets/sheet_points.dart';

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

class AccountActionSheet extends ConsumerStatefulWidget {
  const AccountActionSheet({super.key, required this.account});

  final Account account;

  @override
  ConsumerState<AccountActionSheet> createState() => _AccountActionSheetState();
}

/// Lo escrito confirma la suspensión si es el usuario, con o sin "@", sin
/// importar mayúsculas ni espacios a los lados.
bool confirmsUsername(String typed, String username) {
  var text = typed.trim().toLowerCase();
  if (text.startsWith('@')) text = text.substring(1);
  return text == username.toLowerCase();
}

class _AccountActionSheetState extends ConsumerState<AccountActionSheet> {
  final _confirmation = TextEditingController();

  Account get account => widget.account;

  @override
  void dispose() {
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final navigator = Navigator.of(context);
    final notice = await ref
        .read(accountActionViewModelProvider.notifier)
        .submit(account);
    if (notice != null) navigator.pop(notice);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(accountActionViewModelProvider);
    final busy = state.isSending;
    final content = _contentFor(account);
    // Suspender es delicado: se escribe el usuario para confirmar (U5c).
    final needsConfirmation = content.action?.isDanger ?? false;
    final confirmed =
        !needsConfirmation ||
        confirmsUsername(_confirmation.text, account.username);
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
          SheetPoints([
            for (final point in content.points) TextSpan(text: point),
          ]),
          if (needsConfirmation) ...[
            const SizedBox(height: 14),
            AppTextField(
              label: 'Escribe ${account.username} para confirmar',
              controller: _confirmation,
              enabled: !busy,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (confirmed && !busy) _submit();
              },
            ),
          ],
          FormMessage(state.errorMessage),
          const SizedBox(height: 18),
          if (content.action case final action?) ...[
            PrimaryButton(
              label: action.label,
              icon: action.icon,
              onPressed: confirmed ? _submit : null,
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
        points: const ['No se puede suspender a un superusuario.'],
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
        points: [
          'No podrá iniciar sesión mientras dure.',
          'Se cierran todas sus sesiones.',
          // Un correo sin verificar puede ser de otra persona (D92).
          if (account.state == AccountState.unverified)
            'No le enviamos correo: el suyo no está verificado.'
          else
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
