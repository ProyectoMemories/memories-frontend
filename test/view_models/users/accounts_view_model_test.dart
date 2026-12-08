import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/admin_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/users/accounts_view_model.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'admin_fakes.dart';

void main() {
  late FakeAdminRepository repository;

  ProviderContainer buildContainer({
    SessionStatus session = SessionStatus.signedIn,
  }) {
    final container = ProviderContainer.test(
      overrides: [
        adminRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(() => FakeSessionNotifier(session)),
        accountsSearchDelayProvider.overrideWithValue(
          const Duration(milliseconds: 10),
        ),
      ],
    );
    // autoDispose: sin alguien que escuche, se descartaría en cada lectura.
    container.listen(accountsViewModelProvider, (_, _) {});
    return container;
  }

  Future<AccountsList> loaded(ProviderContainer container) =>
      container.read(accountsViewModelProvider.future);

  AccountsViewModel viewModel(ProviderContainer container) =>
      container.read(accountsViewModelProvider.notifier);

  Future<void> waitSearch() =>
      Future<void>.delayed(const Duration(milliseconds: 30));

  setUp(() => repository = FakeAdminRepository());

  test('pide la primera página sin búsqueda', () async {
    final container = buildContainer();

    final list = await loaded(container);

    expect(list.items.map((a) => a.username), ['ana', 'luis']);
    expect(list.hasMore, isFalse);
    expect(repository.listCalls, [(search: '', cursor: null)]);
  });

  test('sin sesión no pide nada', () async {
    final container = buildContainer(session: SessionStatus.signedOut);

    expect((await loaded(container)).items, isEmpty);
    expect(repository.listCalls, isEmpty);
  });

  test('escribir rápido hace una sola búsqueda, con el último texto', () async {
    final container = buildContainer();
    await loaded(container);

    viewModel(container)
      ..search('a')
      ..search('an')
      ..search(' ana ');
    await waitSearch();
    final list = await loaded(container);

    expect(repository.listCalls.skip(1), [(search: 'ana', cursor: null)]);
    expect(list.items.map((a) => a.username), ['ana']);
  });

  test('una búsqueda vieja que llega tarde se descarta', () async {
    final slow = Completer<AccountPage>();
    repository.onList = (search, _) => search == 'lu'
        ? slow.future
        : Future.value(AccountPage(items: [account('ana')], nextCursor: null));
    final container = buildContainer();
    await loaded(container);

    viewModel(container).search('lu');
    await waitSearch();
    viewModel(container).search('an');
    await waitSearch();
    slow.complete(AccountPage(items: [account('luis')], nextCursor: null));
    final list = await loaded(container);

    expect(list.items.map((a) => a.username), ['ana']);
  });

  test('cambiar el filtro pide desde el principio con la búsqueda', () async {
    final container = buildContainer();
    await loaded(container);
    viewModel(container).search('lu');
    await waitSearch();
    await loaded(container);

    viewModel(container).filter(AccountsFilter.suspended);
    await loaded(container);

    expect(repository.filterCalls.last, (
      state: AccountState.suspended,
      superuser: null,
    ));
    expect(repository.listCalls.last, (search: 'lu', cursor: null));
  });

  test('cargar más sigue con el filtro elegido', () async {
    repository.onList = (_, cursor) async => cursor == null
        ? AccountPage(items: [account('ana')], nextCursor: 'c1')
        : AccountPage(items: [account('luis')], nextCursor: null);
    final container = buildContainer();
    viewModel(container).filter(AccountsFilter.superusers);
    await loaded(container);

    await viewModel(container).loadMore();

    expect(repository.filterCalls.last, (state: null, superuser: true));
    expect(repository.listCalls.last.cursor, 'c1');
  });

  test('cargar más agrega la página siguiente sin repetir', () async {
    repository.onList = (_, cursor) async => cursor == null
        ? AccountPage(items: [account('ana')], nextCursor: 'c1')
        : AccountPage(items: [account('luis')], nextCursor: null);
    final container = buildContainer();
    await loaded(container);

    await viewModel(container).loadMore();

    final list = container.read(accountsViewModelProvider).value!;
    expect(list.items.map((a) => a.username), ['ana', 'luis']);
    expect(list.hasMore, isFalse);
    expect(repository.listCalls.last, (search: '', cursor: 'c1'));
  });

  test('un segundo toque mientras carga más no pide otra vez', () async {
    final gate = Completer<AccountPage>();
    repository.onList = (_, cursor) => cursor == null
        ? Future.value(AccountPage(items: [account('ana')], nextCursor: 'c1'))
        : gate.future;
    final container = buildContainer();
    await loaded(container);

    final first = viewModel(container).loadMore();
    await viewModel(container).loadMore();
    expect(
      container.read(accountsViewModelProvider).value!.isLoadingMore,
      isTrue,
    );
    gate.complete(AccountPage(items: [account('luis')], nextCursor: null));
    await first;

    expect(repository.listCalls, hasLength(2));
  });

  test(
    'si falla cargar más, quedan las de antes y se puede reintentar',
    () async {
      repository.onList = (_, cursor) async => cursor == null
          ? AccountPage(items: [account('ana')], nextCursor: 'c1')
          : throw const ApiError(ApiErrorCode.network);
      final container = buildContainer();
      await loaded(container);

      await viewModel(container).loadMore();

      final list = container.read(accountsViewModelProvider).value!;
      expect(list.items.map((a) => a.username), ['ana']);
      expect(list.loadMoreFailed, isTrue);
      expect(list.hasMore, isTrue);
    },
  );

  test(
    'un error de la primera página queda como error; reload vuelve a pedir',
    () async {
      repository.onList = (_, _) async =>
          throw const ApiError(ApiErrorCode.network);
      final container = buildContainer();
      await expectLater(loaded(container), throwsA(isA<ApiError>()));

      repository.onList = null;
      viewModel(container).reload();

      expect((await loaded(container)).items, hasLength(2));
    },
  );

  test(
    'una página de Cargar más que llega después de buscar se descarta',
    () async {
      final page2 = Completer<AccountPage>();
      repository.onList = (search, cursor) {
        if (cursor != null) return page2.future;
        return Future.value(
          search == 'lu'
              ? AccountPage(items: [account('luis')], nextCursor: null)
              : AccountPage(items: [account('ana')], nextCursor: 'c1'),
        );
      };
      final container = buildContainer();
      await loaded(container);

      final more = viewModel(container).loadMore();
      viewModel(container).search('lu');
      await waitSearch();
      page2.complete(AccountPage(items: [account('eva')], nextCursor: null));
      await more;
      final list = await loaded(container);

      expect(list.items.map((a) => a.username), ['luis']);
    },
  );

  test('una página de Cargar más que llega después de cambiar el filtro se descarta', () async {
    final page2 = Completer<AccountPage>();
    repository.onList = (_, cursor) => cursor != null
        ? page2.future
        : Future.value(AccountPage(items: [account('ana')], nextCursor: 'c1'));
    final container = buildContainer();
    await loaded(container);

    final more = viewModel(container).loadMore();
    viewModel(container).filter(AccountsFilter.suspended);
    final list = await loaded(container);
    page2.complete(AccountPage(items: [account('eva')], nextCursor: null));
    await more;

    expect(list.items.map((a) => a.username), ['ana']);
    final now = container.read(accountsViewModelProvider).value!;
    expect(now.items.map((a) => a.username), ['ana']);
    expect(now.isLoadingMore, isFalse);
  });

  test('mientras recarga, Cargar más no pide nada', () async {
    final reloadGate = Completer<AccountPage>();
    var firstLoad = true;
    repository.onList = (_, cursor) {
      if (firstLoad) {
        firstLoad = false;
        return Future.value(
          AccountPage(items: [account('ana')], nextCursor: 'c1'),
        );
      }
      return reloadGate.future;
    };
    final container = buildContainer();
    await loaded(container);

    viewModel(container).reload();
    await Future<void>.delayed(Duration.zero);
    await viewModel(container).loadMore();

    expect(repository.listCalls.where((c) => c.cursor != null), isEmpty);
    reloadGate.complete(AccountPage(items: [account('ana')], nextCursor: null));
  });
}
