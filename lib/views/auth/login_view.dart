import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/auth/login_notice.dart';
import '../../view_models/auth/login_view_model.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_password_field.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_toast.dart';
import '../widgets/form_error_text.dart';
import 'polaroid_header.dart';

/// Iniciar sesión (HU-01), pantalla "Iniciar sesión" del mockup.
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    // "Contraseña cambiada. Inicia sesión." al volver de cambiarla (HU-04,
    // HU-05). Después del primer frame: el aviso necesita el Scaffold.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notice = ref.read(loginNoticeProvider.notifier).take();
      if (notice != null) showAppToast(context, notice);
    });
  }

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    ref
        .read(loginViewModelProvider.notifier)
        .submit(identifier: _identifier.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginViewModelProvider);
    // Cuenta sin verificar: a "Revisa tu correo" (HU-01).
    ref.listen(loginViewModelProvider, (previous, next) {
      if (next.unverified && previous?.unverified != true) {
        context.go(AppRoutes.checkEmail, extra: next.unverifiedEmail);
      }
      announceIfFieldErrors(context, next);
    });
    return Scaffold(
      body: SafeArea(
        // El área que se desplaza ocupa toda la ventana: así, en PC, la barra
        // de desplazamiento va pegada al borde derecho, como en las demás
        // pantallas, y no al lado de la columna. Si el contenido cabe, queda
        // centrado en alto.
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 26),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0, viewport.maxHeight - 26),
              ),
              child: Center(
                child: ConstrainedBox(
                  // Un solo diseño: en pantallas anchas, una columna centrada.
                  constraints: const BoxConstraints(
                    maxWidth: AppLayout.narrowWidth,
                  ),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const PolaroidHeader(),
                        const _LoginTitle(),
                        const SizedBox(height: 18),
                        ..._fields(state),
                        ..._actions(state),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Correo o usuario, contraseña y los dos enlaces de ayuda.
  List<Widget> _fields(LoginState state) => [
    AppTextField(
      label: 'Correo o nombre de usuario',
      controller: _identifier,
      hint: 'tu@correo.com',
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.username, AutofillHints.email],
      errorText: state.errors[LoginField.identifier],
      enabled: !state.isSending,
    ),
    const SizedBox(height: 14),
    AppPasswordField(
      label: 'Contraseña',
      controller: _password,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
      errorText: state.errors[LoginField.password],
      enabled: !state.isSending,
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextButton(
          onPressed: state.isSending
              ? null
              : () => context.go(AppRoutes.forgotPassword),
          child: const Text('¿Olvidaste tu contraseña?'),
        ),
        // Sin correo verificado, entrar con la contraseña equivocada da el
        // error general; desde aquí se pide otro enlace sin ella (HU-05).
        TextButton(
          onPressed: state.isSending
              ? null
              : () => context.go(AppRoutes.checkEmail),
          child: const Text('¿No te llegó el correo de verificación?'),
        ),
      ],
    ),
  ];

  /// El error del envío, "Entrar" y "Crear cuenta".
  List<Widget> _actions(LoginState state) => [
    // Sin FormMessage: aquí va con otro espacio y con el anuncio de la
    // cuenta regresiva (specs/clean-code, design).
    if (state.errorMessage case final message?) ...[
      const SizedBox(height: 4),
      FormErrorText(message, announcement: state.errorAnnouncement),
    ],
    const SizedBox(height: 14),
    // Siempre responde: si falta algo, el campo lo dice.
    PrimaryButton(
      label: 'Entrar',
      onPressed: _submit,
      isLoading: state.isSending,
    ),
    const SizedBox(height: 12),
    SecondaryButton(
      label: 'Crear cuenta',
      onPressed: state.isSending ? null : () => context.go(AppRoutes.register),
    ),
  ];
}

/// "Memories" y la frase bajo el nombre.
class _LoginTitle extends StatelessWidget {
  const _LoginTitle();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Memories',
          style: textTheme.displaySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Tus fotos, con la historia que las hizo importantes.',
          style: textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
