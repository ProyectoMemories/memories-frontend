import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/admin_repository.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';

/// Lista de Administración (HU-08 de users, design.md §11).
@immutable
class AccountsList {
  const AccountsList({
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<Account> items;
  final String? nextCursor;
  final bool isLoadingMore;

  /// Falló "Cargar más": las cuentas de antes siguen y se puede reintentar.
  final bool loadMoreFailed;

  bool get hasMore => nextCursor != null;

  AccountsList copyWith({
    List<Account>? items,
    String? nextCursor,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) => AccountsList(
    items: items ?? this.items,
    nextCursor: nextCursor ?? this.nextCursor,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
  );
}

/// Cuánto se espera sin escribir antes de buscar. Los tests lo acortan.
final accountsSearchDelayProvider = Provider<Duration>(
  (_) => const Duration(milliseconds: 400),
);

/// Texto que se está buscando, ya con la espera cumplida.
class AccountsSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String text) => state = text;
}

final accountsSearchProvider =
    NotifierProvider.autoDispose<AccountsSearch, String>(AccountsSearch.new);

class AccountsViewModel extends AsyncNotifier<AccountsList> {
  Timer? _searchDelay;

  /// Sube en cada build (búsqueda nueva o recarga): una página de "Cargar
  /// más" pedida antes ya no corresponde y se descarta.
  int _generation = 0;

  @override
  Future<AccountsList> build() async {
    _generation++;
    // El timer no se cancela aquí: build corre también al buscar y al
    // recargar. Si la pantalla se cerró, el timer revisa ref.mounted.
    // Sin sesión no pide nada: al salir no quedan datos de esta cuenta.
    if (ref.watch(sessionProvider) != SessionStatus.signedIn) {
      return const AccountsList();
    }
    // Una búsqueda nueva vuelve a construir: Riverpod descarta la respuesta
    // de la anterior si llega tarde.
    final search = ref.watch(accountsSearchProvider);
    final page = await ref
        .read(adminRepositoryProvider)
        .listAccounts(search: search);
    return AccountsList(items: page.items, nextCursor: page.nextCursor);
  }

  /// Busca cuando se deja de escribir; escribir rápido hace una sola petición.
  void search(String text) {
    _searchDelay?.cancel();
    _searchDelay = Timer(ref.read(accountsSearchDelayProvider), () {
      if (!ref.mounted) return;
      ref.read(accountsSearchProvider.notifier).set(text.trim());
    });
  }

  /// Agrega la página siguiente. Un segundo toque mientras carga no hace nada.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        state.isLoading ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }
    final generation = _generation;
    final loading = current.copyWith(
      isLoadingMore: true,
      loadMoreFailed: false,
    );
    state = AsyncData(loading);
    final repository = ref.read(adminRepositoryProvider);
    final search = ref.read(accountsSearchProvider);
    AccountPage? page;
    final error = await callApi(() async {
      page = await repository.listAccounts(
        search: search,
        cursor: current.nextCursor,
      );
    }, 'al cargar más cuentas');
    // Si mientras tanto se buscó otra cosa o se recargó, esta página ya no va.
    if (!ref.mounted || generation != _generation || state.isLoading) return;
    final next = page;
    state = AsyncData(
      error != null || next == null
          ? current.copyWith(loadMoreFailed: true)
          : AccountsList(
              items: [...current.items, ...next.items],
              nextCursor: next.nextCursor,
            ),
    );
  }

  /// Vuelve a pedir desde el principio, con la misma búsqueda.
  void reload() => ref.invalidateSelf();
}

final accountsViewModelProvider =
    AsyncNotifierProvider.autoDispose<AccountsViewModel, AccountsList>(
      AccountsViewModel.new,
      // Sin reintentos solos: "Reintentar" lo decide la persona.
      retry: (_, _) => null,
    );
