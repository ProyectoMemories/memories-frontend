import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/albums/my_albums_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';

void main() {
  late FakeAlbumsRepository repository;

  ProviderContainer buildContainer([
    SessionStatus session = SessionStatus.signedIn,
  ]) {
    final container = ProviderContainer.test(
      overrides: [
        albumsRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(() => FakeSessionNotifier(session)),
      ],
    );
    container.listen(myAlbumsProvider, (_, _) {});
    return container;
  }

  Future<AlbumList> loaded(ProviderContainer container) =>
      container.read(myAlbumsProvider.future);

  void setSession(ProviderContainer container, SessionStatus status) =>
      (container.read(sessionProvider.notifier) as FakeSessionNotifier).emit(
        status,
      );

  setUp(() => repository = FakeAlbumsRepository());

  test('pide la primera página', () async {
    final list = await loaded(buildContainer());

    expect(list.items.map((a) => a.name), ['Familia', 'Viaje']);
    expect(list.hasMore, isFalse);
    expect(repository.listCalls, [null]);
  });

  test('sin sesión no pide nada', () async {
    final list = await loaded(buildContainer(SessionStatus.signedOut));

    expect(list.items, isEmpty);
    expect(repository.listCalls, isEmpty);
  });

  test(
    'cerrar sesión y entrar con otra cuenta muestra solo la nueva',
    () async {
      final container = buildContainer();
      await loaded(container);

      setSession(container, SessionStatus.signedOut);
      expect((await loaded(container)).items, isEmpty);

      repository.onList = (_) async =>
          AlbumPage(items: [fakeAlbum('De Luis')], nextCursor: null);
      setSession(container, SessionStatus.signedIn);

      expect((await loaded(container)).items.map((a) => a.name), ['De Luis']);
    },
  );

  test('si la cuenta anterior responde tarde, no pisa a la nueva', () async {
    final slow = Completer<AlbumPage>();
    repository.onList = (_) => slow.future;
    final container = buildContainer();

    setSession(container, SessionStatus.signedOut);
    repository.onList = (_) async =>
        AlbumPage(items: [fakeAlbum('De Luis')], nextCursor: null);
    setSession(container, SessionStatus.signedIn);
    await loaded(container);

    slow.complete(AlbumPage(items: [fakeAlbum('De Ana')], nextCursor: null));
    await pumpEventQueue();
    expect(
      container.read(myAlbumsProvider).value!.items.single.name,
      'De Luis',
    );
  });

  test('owned y shared separan por rol', () async {
    repository.onList = (_) async => AlbumPage(
      items: [
        fakeAlbum('Mío'),
        fakeAlbum('De Ana', role: AlbumRole.editor),
        fakeAlbum('De Luis', role: AlbumRole.viewer),
      ],
      nextCursor: null,
    );

    final list = await loaded(buildContainer());

    expect(list.owned.map((a) => a.name), ['Mío']);
    expect(list.shared.map((a) => a.name), ['De Ana', 'De Luis']);
  });

  group('loadMore', () {
    setUp(() {
      repository.onList = (cursor) async => cursor == null
          ? AlbumPage(items: [fakeAlbum('Uno')], nextCursor: 'c1')
          : AlbumPage(items: [fakeAlbum('Dos')], nextCursor: null);
    });

    test('agrega la página siguiente con el cursor', () async {
      final container = buildContainer();
      await loaded(container);

      await container.read(myAlbumsProvider.notifier).loadMore();

      final list = container.read(myAlbumsProvider).value!;
      expect(list.items.map((a) => a.name), ['Uno', 'Dos']);
      expect(list.hasMore, isFalse);
      expect(repository.listCalls, [null, 'c1']);
    });

    test('si falla, no borra lo cargado y se puede reintentar', () async {
      final container = buildContainer();
      await loaded(container);
      repository.onList = (_) async =>
          throw const ApiError(ApiErrorCode.network);

      await container.read(myAlbumsProvider.notifier).loadMore();

      final list = container.read(myAlbumsProvider).value!;
      expect(list.items.map((a) => a.name), ['Uno']);
      expect(list.loadMoreFailed, isTrue);
      expect(list.hasMore, isTrue);
    });

    test('si se recarga mientras llega la página, esa página no va', () async {
      final container = buildContainer();
      await loaded(container);
      final late = Completer<AlbumPage>();
      repository.onList = (cursor) => cursor == null
          ? Future.value(
              AlbumPage(items: [fakeAlbum('Nuevo')], nextCursor: null),
            )
          : late.future;
      final viewModel = container.read(myAlbumsProvider.notifier);

      final more = viewModel.loadMore();
      viewModel.reload();
      await loaded(container);
      late.complete(AlbumPage(items: [fakeAlbum('Dos')], nextCursor: null));
      await more;

      final list = container.read(myAlbumsProvider).value!;
      expect(list.items.map((a) => a.name), ['Nuevo']);
    });

    test(
      'después de una recarga fallida no pide la página siguiente',
      () async {
        final container = buildContainer();
        await loaded(container);
        repository.onList = (_) async =>
            throw const ApiError(ApiErrorCode.network);
        container.read(myAlbumsProvider.notifier).reload();
        await expectLater(loaded(container), throwsA(isA<ApiError>()));

        await container.read(myAlbumsProvider.notifier).loadMore();

        expect(repository.listCalls, [null, null]);
      },
    );

    test('dos toques seguidos piden una sola página', () async {
      final container = buildContainer();
      await loaded(container);
      final viewModel = container.read(myAlbumsProvider.notifier);

      await Future.wait([viewModel.loadMore(), viewModel.loadMore()]);

      expect(repository.listCalls, [null, 'c1']);
    });
  });

  test('reload vuelve a pedir', () async {
    final container = buildContainer();
    await loaded(container);

    container.read(myAlbumsProvider.notifier).reload();
    await loaded(container);

    expect(repository.listCalls, [null, null]);
  });
}
