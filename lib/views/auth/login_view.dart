import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/auth/login_notice.dart';
import '../../view_models/auth/login_view_model.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_password_field.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_toast.dart';
import '../widgets/form_error_text.dart';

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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 26),
            child: ConstrainedBox(
              // Un solo diseño: en pantallas anchas, una columna centrada. Va
              // sin MaxWidthBox: dentro del scroll centrado basta limitar el
              // ancho, y un Align cambiaría cómo se mide la columna.
              constraints: const BoxConstraints(
                maxWidth: AppLayout.narrowWidth,
              ),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _PolaroidHeader(),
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
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'Correo o nombre de usuario',
                      controller: _identifier,
                      hint: 'tu@correo.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [
                        AutofillHints.username,
                        AutofillHints.email,
                      ],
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
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: state.isSending
                            ? null
                            : () => context.go(AppRoutes.forgotPassword),
                        child: const Text('¿Olvidaste tu contraseña?'),
                      ),
                    ),
                    if (state.errorMessage case final message?) ...[
                      const SizedBox(height: 4),
                      FormErrorText(
                        message,
                        announcement: state.errorAnnouncement,
                      ),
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
                      onPressed: state.isSending
                          ? null
                          : () => context.go(AppRoutes.register),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Las tres polaroids de la cabecera del mockup. Es decoración: el lector de
/// pantalla la salta.
class _PolaroidHeader extends StatelessWidget {
  const _PolaroidHeader();

  @override
  Widget build(BuildContext context) {
    // Posiciones del mockup (390 px de ancho), recortadas a lo que ocupan
    // las fotos. Se achica en pantallas angostas.
    return ExcludeSemantics(
      child: SizedBox(
        height: 250,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 330,
            height: 250,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _Polaroid(
                  left: 0,
                  top: 30,
                  photo: const Size(134, 130),
                  degrees: -7,
                  color: AppColors.polaroidPhotos[0],
                ),
                _Polaroid(
                  left: 166,
                  top: 14,
                  photo: const Size(134, 130),
                  degrees: 5,
                  color: AppColors.polaroidPhotos[1],
                ),
                _Polaroid(
                  left: 84,
                  top: 66,
                  photo: const Size(144, 140),
                  degrees: -1,
                  color: AppColors.polaroidPhotos[2],
                  caption: 'marzo, 2026',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Polaroid extends StatelessWidget {
  const _Polaroid({
    required this.left,
    required this.top,
    required this.photo,
    required this.degrees,
    required this.color,
    this.caption,
  });

  final double left;
  final double top;
  final Size photo;
  final double degrees;
  final Color color;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: degrees * math.pi / 180,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(4),
            boxShadow: const [
              BoxShadow(
                color: AppColors.polaroidShadow,
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: photo.width,
                height: photo.height,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(
                height: caption == null ? 28 : 32,
                child: caption == null
                    ? null
                    : Center(
                        child: Text(
                          caption!,
                          style: textTheme.bodyMedium?.copyWith(
                            fontFamily: AppFonts.titles,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: AppColors.label,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
