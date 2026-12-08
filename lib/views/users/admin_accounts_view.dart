import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/api_error.dart';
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
import 'account_card.dart';
import 'accounts_filter_bar.dart';

/// "Administración" del superusuario (HU-08 de users, RF-15, design.md §11):
/// buscar cuentas y abrir la hoja para suspender o levantar la suspensión.
class AdminAccountsView extends ConsumerWidget {
  const AdminAccountsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myProfileProvider);
    // Quien no es superusuario ve lo mismo que en una ruta que no existe
    // (D91). Si el perfil no cargó, o el rol se quitó con la sesión abierta,
    // lo dice el 404 de la API.
    final notSuperuser = switch (profile) {
      AsyncData(:final value) => value?.isSuperuser != true,
      _ => false,
    };
    if (notSuperuser || _isNotFound(ref.watch(accountsViewModelProvider))) {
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

bool _isNotFound(AsyncValue<AccountsList> accounts) => switch (accounts.error) {
  ApiError(code: ApiErrorCode.notFound) => true,
  _ => false,
};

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
    final filter = ref.watch(accountsFilterProvider);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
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
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 10),
          sliver: SliverToBoxAdapter(
            child: AccountsFilterBar(
              selected: filter,
              onSelected: viewModel.filter,
            ),
          ),
        ),
        ...switch (accounts) {
          AsyncData(:final value) => _list(value, viewModel),
          // Al reintentar después de un error: que se vea que está cargando.
          AsyncError() when !accounts.isLoading => [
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
      final filtered = ref.read(accountsFilterProvider) != AccountsFilter.all;
      // Lo ya buscado, no lo que se está escribiendo. Sin búsqueda ni filtro
      // la lista nunca está vacía: el superusuario siempre aparece.
      final searching = ref.read(accountsSearchProvider).isNotEmpty;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              searching
                  ? (filtered
                        ? 'No hay cuentas con ese usuario o correo en este filtro.'
                        : 'No hay cuentas con ese usuario o correo.')
                  : 'No hay cuentas en este filtro.',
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
          itemBuilder: (context, index) => AccountCard(list.items[index]),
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
