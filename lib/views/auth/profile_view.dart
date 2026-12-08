import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/auth/profile_view_model.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../../view_models/users/profile_notice.dart';
import '../app_router.dart';
import '../home_view.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../users/deactivate_account_sheet.dart';
import '../users/delete_account_sheet.dart';
import '../users/profile_header.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/app_toast.dart';
import '../widgets/max_width_box.dart';

/// Perfil (HU-07): la cabecera de `users`, Editar perfil, Cambiar
/// contraseña, Administración (solo el superusuario, U5), Cerrar sesión,
/// Desactivar y Eliminar cuenta.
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
    // Solo con el perfil ya cargado: mientras carga o si falló, no se ve.
    final isSuperuser = switch (ref.watch(myProfileProvider)) {
      AsyncData(:final value?) => value.isSuperuser,
      _ => false,
    };
    return Scaffold(
      body: SafeArea(
        child: MaxWidthBox(
          maxWidth: AppLayout.wideWidth,
          alignment: Alignment.topCenter,
          // Con desplazamiento: con "Administración" (U5) las filas no caben
          // en un teléfono bajo o con la letra grande.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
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
                      if (isSuperuser) ...[
                        const Divider(height: 1, indent: 52),
                        _ProfileRow(
                          icon: Icons.shield_outlined,
                          label: 'Administración',
                          subtitle: 'Solo lo ve el superusuario',
                          onTap: () => context.go(AppRoutes.adminAccounts),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _Card(
                  child: Column(
                    children: [
                      _ProfileRow(
                        icon: Icons.logout,
                        label: 'Cerrar sesión',
                        isLoading: state.isLoggingOut,
                        onTap: () => ref
                            .read(profileViewModelProvider.notifier)
                            .logOut(),
                      ),
                      const Divider(height: 1, indent: 52),
                      _ProfileRow(
                        icon: Icons.dark_mode_outlined,
                        label: 'Desactivar cuenta',
                        subtitle: 'Vuelve cuando quieras',
                        onTap: () => showDeactivateAccountSheet(context),
                      ),
                      const Divider(height: 1, indent: 52),
                      _ProfileRow(
                        icon: Icons.delete_outline,
                        label: 'Eliminar cuenta',
                        subtitle: 'Tienes 30 días para arrepentirte',
                        isDanger: true,
                        onTap: () => showDeleteAccountSheet(context),
                      ),
                    ],
                  ),
                ),
              ],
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

/// Título de una fila (15 px, 800, igual en todas) y su subtítulo opcional
/// (12 px, 700, `textSecondary`), medidos del mockup.
class _RowText extends StatelessWidget {
  const _RowText({
    required this.label,
    required this.subtitle,
    required this.color,
  });

  final String label;
  final String? subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 1),
            Text(
              subtitle,
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Fila de las tarjetas de Perfil (58 px de alto en el mockup).
class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.isLoading = false,
    this.isDanger = false,
  });

  final IconData icon;
  final String label;

  /// Línea chica bajo el título ("Vuelve cuando quieras"), como en el mockup.
  final String? subtitle;
  final VoidCallback onTap;
  final bool isLoading;

  /// Ícono y título en rojo ("Eliminar cuenta"); el subtítulo no cambia.
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final color = isDanger ? AppColors.danger : AppColors.textPrimary;
    return InkWell(
      onTap: isLoading ? null : onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 14),
              Expanded(
                child: _RowText(label: label, subtitle: subtitle, color: color),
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
