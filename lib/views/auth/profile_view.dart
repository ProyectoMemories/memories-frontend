import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/auth/profile_view_model.dart';
import '../../view_models/users/profile_notice.dart';
import '../app_router.dart';
import '../home_view.dart';
import '../theme/app_colors.dart';
import '../users/profile_header.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/app_toast.dart';

/// Perfil provisional (HU-07): la cabecera de `users`, Editar perfil (HU-02
/// de users), Cambiar contraseña y Cerrar sesión. Las demás filas del mockup
/// llegan con sus pantallas.
class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // "Perfil actualizado" al volver de Editar perfil (HU-02). Perfil sigue
    // montado debajo (es la ruta padre), por eso se escucha y no se lee en
    // initState. Se muestra en el cuadro siguiente, cuando ya se volvió.
    ref.listen(profileNoticeProvider, (_, next) {
      if (next == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final notice = ref.read(profileNoticeProvider.notifier).take();
        if (notice != null) showAppToast(context, notice);
      });
    });
    final state = ref.watch(profileViewModelProvider);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Perfil',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  const ProfileHeader(),
                  const SizedBox(height: 14),
                  // En el mockup también lleva "Administración", que llega
                  // después.
                  _Card(
                    child: Column(
                      children: [
                        _ProfileRow(
                          icon: Icons.edit_outlined,
                          label: 'Editar perfil',
                          onTap: () => context.go(AppRoutes.editProfile),
                        ),
                        const Divider(height: 1, indent: 52),
                        _ProfileRow(
                          icon: Icons.lock_outline,
                          label: 'Cambiar contraseña',
                          onTap: () => context.go(AppRoutes.changePassword),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _Card(
                    child: _ProfileRow(
                      icon: Icons.logout,
                      label: 'Cerrar sesión',
                      isLoading: state.isLoggingOut,
                      onTap: () =>
                          ref.read(profileViewModelProvider.notifier).logOut(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        current: AppTab.profile,
        onSelect: (tab) => goToTab(context, tab),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Fila de las tarjetas de Perfil (58 px de alto en el mockup).
class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textPrimary),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (isLoading)
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: 'Cerrando sesión',
                  ),
                )
              else
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
