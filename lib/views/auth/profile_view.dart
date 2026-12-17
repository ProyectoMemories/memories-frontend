import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/auth/profile_view_model.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../../view_models/users/profile_notice.dart';
import '../app_router.dart';
import '../home_view.dart';
import '../theme/app_colors.dart';
import '../users/deactivate_account_sheet.dart';
import '../users/delete_account_sheet.dart';
import '../users/profile_header.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/app_toast.dart';
import '../widgets/max_width_box.dart';
import '../widgets/option_row.dart';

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
        // Con desplazamiento: con "Administración" (U5) las filas no caben
        // en un teléfono bajo o con la letra grande. Ocupa todo el ancho
        // para que en PC la barra vaya al borde de la ventana.
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: MaxWidthBox(
            // El margen va adentro: el contenido sigue en 680 px en PC.
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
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
                        OptionRow(
                          icon: Icons.edit_outlined,
                          label: 'Editar perfil',
                          onTap: () => context.go(AppRoutes.editProfile),
                        ),
                        const Divider(height: 1, indent: 52),
                        OptionRow(
                          icon: Icons.lock_outline,
                          label: 'Cambiar contraseña',
                          onTap: () => context.go(AppRoutes.changePassword),
                        ),
                        if (isSuperuser) ...[
                          const Divider(height: 1, indent: 52),
                          OptionRow(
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
                        OptionRow(
                          icon: Icons.logout,
                          label: 'Cerrar sesión',
                          isLoading: state.isLoggingOut,
                          loadingLabel: 'Cerrando sesión',
                          onTap: () => ref
                              .read(profileViewModelProvider.notifier)
                              .logOut(),
                        ),
                        const Divider(height: 1, indent: 52),
                        OptionRow(
                          icon: Icons.dark_mode_outlined,
                          label: 'Desactivar cuenta',
                          subtitle: 'Vuelve cuando quieras',
                          onTap: () => showDeactivateAccountSheet(context),
                        ),
                        const Divider(height: 1, indent: 52),
                        OptionRow(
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
      ),
      bottomNavigationBar: AppBottomBar(
        current: AppTab.profile,
        onSelect: (tab) => goToTab(context, tab),
        onCreateAlbum: () => openNewAlbum(context),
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
