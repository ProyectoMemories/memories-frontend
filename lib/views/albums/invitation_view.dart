import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/album.dart';
import '../../view_models/albums/invitation_text.dart';
import '../../view_models/albums/invitation_view_model.dart';
import '../../view_models/auth/profile_view_model.dart';
import '../../view_models/auth/register_view_model.dart' show todayProvider;
import '../app_router.dart';
import '../widgets/app_buttons.dart';
import '../widgets/auth_layouts.dart';
import 'invitation_card.dart';

/// `/invitations?token=` (V4AceptarInvitacion, HU-12, design.md §10.3). Se
/// abre con o sin sesión (D80).
class InvitationView extends ConsumerWidget {
  const InvitationView({super.key, required this.token});

  final String? token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = invitationViewModelProvider(token);
    void goHome() => context.go(AppRoutes.home);

    ref.listen(provider, (previous, next) {
      if (previous?.value is InvitationAccepted) return;
      if (next.value case InvitationAccepted(:final joined)) {
        context.go(AppRoutes.album(joined.albumId));
      }
    });

    return switch (ref.watch(provider)) {
      AsyncData(
        value: InvitationReady(
          :final preview,
          :final isAccepting,
          :final errorMessage,
        ),
      ) =>
        InvitationCard(
          onBack: goHome,
          title: preview.invitedBy == null
              ? 'Te invitaron a un álbum'
              : '${preview.invitedBy!.fullName} te invitó a su álbum',
          albumName: preview.albumName,
          details: [
            _RoleText(preview.role),
            Text(
              'La invitación '
              '${expiresInText(preview.expiresAt, ref.watch(todayProvider)()).toLowerCase()}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
          errorMessage: errorMessage,
          actions: [
            PrimaryButton(
              label: 'Aceptar invitación',
              isLoading: isAccepting,
              onPressed: ref.read(provider.notifier).accept,
            ),
          ],
        ),
      AsyncData(value: InvitationSignedOut()) => InvitationCard(
        onBack: () => context.go(AppRoutes.login),
        title: 'Te invitaron a un álbum',
        details: const [Text('Entra con la cuenta de ese correo para verla.')],
        actions: [
          PrimaryButton(
            label: 'Iniciar sesión',
            onPressed: () =>
                context.go(loginReturningTo(GoRouterState.of(context).uri)),
          ),
          SecondaryButton(
            label: 'No tengo cuenta: crearla',
            onPressed: () {
              ref.read(invitationSignupProvider.notifier).start();
              context.go(AppRoutes.register);
            },
          ),
        ],
      ),
      AsyncData(value: InvitationProblem(:final kind)) => _Problem(kind),
      AsyncError(:final error) => AuthMessageScaffold(
        onBack: goHome,
        icon: Icons.error_outline,
        title: 'No pudimos abrir la invitación',
        body: Text(InvitationViewModel.messageFor(error)),
        actions: [
          PrimaryButton(
            label: 'Reintentar',
            onPressed: ref.read(provider.notifier).retry,
          ),
        ],
      ),
      // Cargando, o ya aceptada mientras se va al álbum.
      _ => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Abriendo la invitación',
          ),
        ),
      ),
    };
  }
}

class _RoleText extends StatelessWidget {
  const _RoleText(this.role);

  final AlbumRole role;

  @override
  Widget build(BuildContext context) {
    final strong = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w800,
      color: Theme.of(context).colorScheme.onSurface,
    );
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Entrarás como '),
          TextSpan(text: role.label, style: strong),
          TextSpan(text: ': ${roleAllows(role)}.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _Problem extends ConsumerWidget {
  const _Problem(this.kind);

  final InvitationProblemKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void goHome() => context.go(AppRoutes.home);
    final (title, text) = switch (kind) {
      InvitationProblemKind.expired => (
        'La invitación venció',
        'Pídele a quien te invitó que te envíe otra.',
      ),
      InvitationProblemKind.notFound => (
        'Esta invitación ya no sirve',
        'Ya se usó, la anularon o el enlace está incompleto.',
      ),
      InvitationProblemKind.otherAccount => (
        'Esta invitación es para otro correo',
        'Entra con la cuenta a la que llegó.',
      ),
    };
    final isOther = kind == InvitationProblemKind.otherAccount;
    return AuthMessageScaffold(
      onBack: goHome,
      icon: isOther ? Icons.no_accounts_outlined : Icons.link_off,
      title: title,
      body: Text(text),
      actions: [
        if (isOther)
          PrimaryButton(
            label: 'Cerrar sesión',
            // El mismo cierre que Perfil: sale aunque la API falle.
            onPressed: () =>
                ref.read(profileViewModelProvider.notifier).logOut(),
          ),
        if (isOther)
          SecondaryButton(label: 'Ir a Inicio', onPressed: goHome)
        else
          PrimaryButton(label: 'Ir a Inicio', onPressed: goHome),
      ],
    );
  }
}
