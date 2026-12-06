import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/auth/forgot_password_view_model.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_toast.dart';
import '../widgets/auth_layouts.dart';
import '../widgets/form_error_text.dart';

/// Recupera tu contraseña (HU-04): pantallas "Recuperar contraseña" y
/// "Confirmación: enlace enviado" del mockup.
class ForgotPasswordView extends ConsumerStatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  ConsumerState<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends ConsumerState<ForgotPasswordView> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final sent = await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .send(_email.text);
    if (!mounted) return;
    if (sent) {
      showAppToast(context, 'Te enviamos el enlace');
    } else if (ref.read(forgotPasswordViewModelProvider).hasFieldErrors) {
      announceFieldErrors(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(forgotPasswordViewModelProvider);
    final textTheme = Theme.of(context).textTheme;
    void goBack() => context.go(AppRoutes.login);

    return AuthPageScaffold(
      onBack: goBack,
      topBar: AuthTopBar(title: '', onBack: goBack),
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: IconTile(icon: Icons.mail_outline, size: 64),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text('Recupera tu contraseña', style: textTheme.headlineSmall),
        ),
        const SizedBox(height: 8),
        Text(
          'Escribe el correo de tu cuenta y te enviaremos un enlace para '
          'crear una nueva.',
          style: textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.55),
        ),
        const SizedBox(height: 20),
        AppTextField(
          label: 'Correo',
          controller: _email,
          hint: 'tu@correo.com',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) => _send(),
          errorText: state.errors[ForgotPasswordField.email],
          enabled: !state.isSending,
        ),
        if (state.errorMessage case final message?) ...[
          const SizedBox(height: AppSpacing.beforeMessage),
          FormErrorText(message),
        ],
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Enviar enlace',
          onPressed: _send,
          isLoading: state.isSending,
        ),
      ],
    );
  }
}
