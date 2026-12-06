import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/auth/auth_messages.dart';
import '../../view_models/auth/reset_password_view_model.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_password_field.dart';
import '../widgets/auth_layouts.dart';
import '../widgets/form_error_text.dart';

/// `/reset-password?token=` (HU-04): pantalla "Nueva contraseña" del mockup.
///
/// Se abre también con la sesión iniciada: primero la cierra (D80).
class ResetPasswordView extends ConsumerStatefulWidget {
  const ResetPasswordView({super.key, required this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends ConsumerState<ResetPasswordView> {
  final _newPassword = TextEditingController();
  final _repeated = TextEditingController();

  @override
  void dispose() {
    _newPassword.dispose();
    _repeated.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final provider = resetPasswordViewModelProvider(widget.token);
    final saved = await ref
        .read(provider.notifier)
        .save(newPassword: _newPassword.text, repeated: _repeated.text);
    if (!mounted) return;
    if (saved) {
      context.go(AppRoutes.login);
      return;
    }
    final state = ref.read(provider);
    if (state.hasFieldErrors) {
      announceFieldErrors(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(resetPasswordViewModelProvider(widget.token));
    void goToLogin() => context.go(AppRoutes.login);

    if (state.linkInvalid) {
      return AuthMessageScaffold(
        onBack: goToLogin,
        icon: Icons.link_off,
        title: 'El enlace venció',
        body: const Text(AuthMessages.linkInvalid),
        actions: [
          PrimaryButton(
            label: 'Pedir otro enlace',
            onPressed: () => context.go(AppRoutes.forgotPassword),
          ),
          SecondaryButton(label: 'Iniciar sesión', onPressed: goToLogin),
        ],
      );
    }

    final enabled = !state.isSending && !state.isClosingSession;
    // Mientras se guarda no se puede volver: no se sabría si cambió. Mientras
    // se cierra la sesión tampoco: el login, con sesión, llevaría a Inicio.
    final goBack = enabled ? goToLogin : null;
    return AuthFormScaffold(
      onBack: goBack,
      topBar: AuthTopBar(title: 'Nueva contraseña', onBack: goBack),
      title: 'Crea una contraseña nueva',
      footer: PrimaryButton(
        label: 'Guardar contraseña',
        onPressed: enabled ? _save : null,
        isLoading: state.isSending,
      ),
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPasswordField(
                label: 'Contraseña nueva',
                controller: _newPassword,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                helperText: 'De 8 a 64 caracteres.',
                errorText: state.errors[ResetPasswordField.newPassword],
                enabled: enabled,
              ),
              const SizedBox(height: 16),
              AppPasswordField(
                label: 'Confirma la contraseña nueva',
                controller: _repeated,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _save(),
                errorText: state.errors[ResetPasswordField.repeated],
                enabled: enabled,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Al cambiarla, el enlace deja de servir.',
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
