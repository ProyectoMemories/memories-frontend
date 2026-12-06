import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/auth/change_password_view_model.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_password_field.dart';
import '../widgets/auth_layouts.dart';
import '../widgets/form_error_text.dart';

/// Cambiar contraseña con sesión iniciada (HU-05). El mockup tiene la
/// entrada en Perfil pero no la pantalla: va con el estilo de "Nueva
/// contraseña" más "Contraseña actual" (aprobado con la spec).
class ChangePasswordView extends ConsumerStatefulWidget {
  const ChangePasswordView({super.key});

  @override
  ConsumerState<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends ConsumerState<ChangePasswordView> {
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  final _repeated = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _newPassword.dispose();
    _repeated.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // Si sale bien, la app queda sin sesión y el router ya lleva al login.
    final saved = await ref
        .read(changePasswordViewModelProvider.notifier)
        .save(
          currentPassword: _current.text,
          newPassword: _newPassword.text,
          repeated: _repeated.text,
        );
    if (saved || !mounted) return;
    final state = ref.read(changePasswordViewModelProvider);
    final hasFieldError =
        state.currentPasswordError != null ||
        state.newPasswordError != null ||
        state.repeatedError != null;
    if (hasFieldError) announceFieldErrors(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changePasswordViewModelProvider);
    final enabled = !state.isSaving;
    // Mientras se guarda no se puede volver: no se sabría si cambió.
    final goBack = enabled ? () => context.go(AppRoutes.profile) : null;

    return AuthFormScaffold(
      onBack: goBack,
      topBar: AuthTopBar(title: 'Cambiar contraseña', onBack: goBack),
      title: 'Cambia tu contraseña',
      footer: PrimaryButton(
        label: 'Guardar contraseña',
        onPressed: _save,
        isLoading: state.isSaving,
      ),
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPasswordField(
                label: 'Contraseña actual',
                controller: _current,
                textInputAction: TextInputAction.next,
                errorText: state.currentPasswordError,
                enabled: enabled,
              ),
              const SizedBox(height: 16),
              AppPasswordField(
                label: 'Contraseña nueva',
                controller: _newPassword,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                helperText: 'De 8 a 64 caracteres.',
                errorText: state.newPasswordError,
                enabled: enabled,
              ),
              const SizedBox(height: 16),
              AppPasswordField(
                label: 'Confirma la contraseña nueva',
                controller: _repeated,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _save(),
                errorText: state.repeatedError,
                enabled: enabled,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Al cambiarla se cierra la sesión en todos tus dispositivos, '
          'también en este.',
          style: Theme.of(context).textTheme.labelSmall,
        ),
        if (state.errorMessage case final message?) ...[
          const SizedBox(height: AppSpacing.beforeMessage),
          FormErrorText(message),
        ],
      ],
    );
  }
}
