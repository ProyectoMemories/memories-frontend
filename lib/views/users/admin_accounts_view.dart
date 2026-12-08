import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/admin_repository.dart';
import '../../view_models/users/accounts_view_model.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../app_router.dart';
import '../not_found_view.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'account_action_sheet.dart';

/// "Administración" del superusuario (HU-08 de users, RF-15, design.md §11):
/// buscar cuentas y abrir la hoja para suspender o levantar la suspensión.
class AdminAccountsView extends ConsumerWidget {
  const AdminAccountsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myProfileProvider);
    // Quien no es superusuario ve lo mismo que en una ruta que no existe; la
    // API igual le respondería 404 (D91).
    if (profile case AsyncData(:final value) when value?.isSuperuser != true) {
      return const NotFoundView();
    }
    return Scaffold(
      body: SafeArea(
        child: MaxWidthBox(
          maxWidth: AppLayout.wideWidth,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTopBar(
                title: 'Administración',
                onBack: () => context.go(AppRoutes.profile),
              ),
              const Expanded(child: _AccountsBody()),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountsBody extends ConsumerStatefulWidget {
  const _AccountsBody();

  @override
  ConsumerState<_AccountsBody> createState() => _AccountsBodyState();
}

class _AccountsBodyState extends ConsumerState<_AccountsBody> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsViewModelProvider);
    final viewModel = ref.read(accountsViewModelProvider.notifier);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          sliver: SliverToBoxAdapter(
            child: AppTextField(
              label: 'Buscar por usuario o correo',
              controller: _search,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.search,
              onChanged: viewModel.search,
              prefix: const Icon(Icons.search, color: AppColors.textSecondary),
            ),
          ),
        ),
        ...switch (accounts) {
          AsyncData(:final value) => _list(value, viewModel),
          AsyncError() => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: RetryMessage(
                message: 'No pudimos cargar las cuentas.',
                onRetry: viewModel.reload,
              ),
            ),
          ],
          _ => [
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(semanticsLabel: 'Cargando'),
              ),
            ),
          ],
        },
      ],
    );
  }

  List<Widget> _list(AccountsList list, AccountsViewModel viewModel) {
    if (list.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'No hay cuentas con ese usuario o correo.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList.separated(
          itemCount: list.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _AccountCard(list.items[index]),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        sliver: SliverToBoxAdapter(child: _LoadMore(list, viewModel)),
      ),
    ];
  }
}

class _LoadMore extends StatelessWidget {
  const _LoadMore(this.list, this.viewModel);

  final AccountsList list;
  final AccountsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (!list.hasMore) return const SizedBox.shrink();
    if (list.isLoadingMore) {
      return const Center(
        child: SizedBox.square(
          dimension: 44,
          child: Padding(
            padding: EdgeInsets.all(10),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: 'Cargando más cuentas',
            ),
          ),
        ),
      );
    }
    final button = TextButton(
      onPressed: viewModel.loadMore,
      style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
      child: const Text('Cargar más'),
    );
    if (!list.loadMoreFailed) return Center(child: button);
    return RetryMessage(
      message: 'No pudimos cargar más cuentas.',
      onRetry: viewModel.loadMore,
      inline: true,
    );
  }
}

/// Tarjeta de una cuenta: nombre, `@usuario · correo` y su estado.
class _AccountCard extends StatelessWidget {
  const _AccountCard(this.account);

  final Account account;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tags = [if (account.isSuperuser) 'Superusuario', account.state.label];
    return Semantics(
      button: true,
      label:
          '${account.displayName}, @${account.username}, ${account.email}, '
          '${tags.join(', ')}',
      excludeSemantics: true,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showAccountActionSheet(context, account),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          account.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '@${account.username} · ${account.email}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 4,
                    children: [
                      if (account.isSuperuser)
                        const _Tag(
                          'Superusuario',
                          color: AppColors.primary,
                          icon: Icons.shield_outlined,
                        ),
                      _Tag(account.state.label, color: _colorOf(account.state)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Color _colorOf(AccountState state) => switch (state) {
    AccountState.suspended => AppColors.danger,
    AccountState.pendingDeletion => AppColors.textSecondary,
    _ => AppColors.primary,
  };
}

/// Etiqueta de estado: texto de 12 px en el color dado, sobre ese color suave.
class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            if (icon != null) Icon(icon, size: 14, color: color),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
