import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/legal/privacy_policy_view_model.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/auth_layouts.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'policy_markdown.dart';

/// "Política de privacidad" (HU-01 de privacy-policy, RN-50, D84). Pública:
/// se ve igual con o sin sesión.
class PrivacyPolicyView extends ConsumerWidget {
  const PrivacyPolicyView({super.key});

  /// Vuelve a la pantalla anterior (Registro 2 la abre con `push`). Si se
  /// abrió directo, lleva a Iniciar sesión; con sesión, el router manda a
  /// Inicio.
  static void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policy = ref.watch(privacyPolicyProvider);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Un texto largo se lee mejor más ancho en PC (HU-06); en el
            // teléfono no cambia, porque la pantalla es más angosta.
            MaxWidthBox(
              maxWidth: AppLayout.wideWidth,
              child: AuthTopBar(
                title: 'Política de privacidad',
                onBack: () => _goBack(context),
              ),
            ),
            Expanded(
              child: switch (policy) {
                AsyncData(:final value) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  child: MaxWidthBox(
                    maxWidth: AppLayout.wideWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Versión ${value.version}',
                          style: textTheme.labelSmall,
                        ),
                        const SizedBox(height: 16),
                        PolicyMarkdown(value.text),
                      ],
                    ),
                  ),
                ),
                AsyncError() => RetryMessage(
                  message: 'No pudimos cargar la política.',
                  onRetry: () =>
                      ref.read(privacyPolicyProvider.notifier).retry(),
                ),
                _ => const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Cargando la política',
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
