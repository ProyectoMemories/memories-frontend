import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/memories/album_memories_view_model.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'memories_fakes.dart';

const albumId = 'a1';

void main() {
  late FakeMemoriesRepository repository;
  late FakeSessionNotifier session;

  ProviderContainer buildContainer([
    SessionStatus status = SessionStatus.signedIn,
  ]) {
    session = FakeSessionNotifier(status);
    final container = ProviderContainer.test(
      overrides: [
        memoriesRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(() => session),
      ],
    );
    container.listen(albumMemoriesProvider(albumId), (_, _) {});
    return container;
  }

  AlbumMemoriesViewModel notifier(ProviderContainer container) =>
      container.read(albumMemoriesProvider(albumId).notifier);

  List<(String, MemoryStatus)> items(ProviderContainer container) => [
    for (final memory
        in container.read(albumMemoriesProvider(albumId)).value!.items)
      (memory.id, memory.status),
  ];

  setUp(() => repository = FakeMemoriesRepository());

  test('pide la primera página del álbum', () async {
    final container = buildContainer();
    final list = await container.read(albumMemoriesProvider(albumId).future);

    expect(list.items.map((memory) => memory.id), ['m2', 'm1']);
    expect(list.hasMore, isFalse);
    expect(repository.listCalls, [(albumId, null)]);
  });

  test(
    'sin sesión no pide nada; al entrar con otra cuenta, sí (RNF-02)',
    () async {
      final container = buildContainer(SessionStatus.signedOut);
      final empty = await container.read(albumMemoriesProvider(albumId).future);
      expect(empty.items, isEmpty);
      expect(repository.listCalls, isEmpty);

      session.emit(SessionStatus.signedIn);
      final list = await container.read(albumMemoriesProvider(albumId).future);
      expect(list.items, hasLength(2));
    },
  );

  test('loadMore agrega la página siguiente con el cursor', () async {
    repository.onList = (cursor) async => cursor == null
        ? MemoryPage(items: [fakeMemory('m3')], nextCursor: 'c-1')
        : MemoryPage(items: [fakeMemory('m2')], nextCursor: null);
    final container = buildContainer();
    await container.read(albumMemoriesProvider(albumId).future);

    await notifier(container).loadMore();

    expect(items(container).map((item) => item.$1), ['m3', 'm2']);
    expect(repository.listCalls.last, (albumId, 'c-1'));
  });

  test(
    'un loadMore que falla deja los de antes y permite reintentar',
    () async {
      repository.onList = (cursor) async => cursor == null
          ? MemoryPage(items: [fakeMemory('m3')], nextCursor: 'c-1')
          : throw const ApiError(ApiErrorCode.network);
      final container = buildContainer();
      await container.read(albumMemoriesProvider(albumId).future);

      await notifier(container).loadMore();

      final list = container.read(albumMemoriesProvider(albumId)).value!;
      expect(list.loadMoreFailed, isTrue);
      expect(list.items, hasLength(1));
    },
  );

  test('added va primero, replaced en su lugar y removed lo quita', () async {
    final container = buildContainer();
    await container.read(albumMemoriesProvider(albumId).future);
    final model = notifier(container);

    model.added(fakeMemory('nuevo'));
    model.replaced(fakeMemory('m2', status: MemoryStatus.failed));
    model.removed('m1');

    expect(items(container), [
      ('nuevo', MemoryStatus.ready),
      ('m2', MemoryStatus.failed),
    ]);
  });

  test('pregunta cada 3 s por los que se generan y para al terminar (P4)', () {
    fakeAsync((async) {
      repository.onList = (_) async => MemoryPage(
        items: [
          fakeMemory('m2', status: MemoryStatus.generating),
          fakeMemory('m1'),
        ],
        nextCursor: null,
      );
      var calls = 0;
      repository.onGet = (id) async => fakeMemory(
        id,
        status: ++calls < 2 ? MemoryStatus.generating : MemoryStatus.ready,
      );
      final container = buildContainer();
      async.flushMicrotasks();

      async.elapse(const Duration(seconds: 2));
      expect(repository.getCalls, isEmpty);
      async.elapse(const Duration(seconds: 1));
      expect(repository.getCalls, ['m2']);
      async.elapse(generatingPollInterval);
      expect(repository.getCalls, ['m2', 'm2']);
      expect(items(container).first, ('m2', MemoryStatus.ready));

      async.elapse(generatingPollInterval * 3);
      expect(repository.getCalls, hasLength(2));
      // Solo pidió ese: m1 ya estaba listo.
      expect(repository.listCalls, hasLength(1));
    });
  });

  test('uno que ya no está (404) se quita; uno que falló deja de pedirse', () {
    fakeAsync((async) {
      repository.onList = (_) async => MemoryPage(
        items: [
          fakeMemory('m2', status: MemoryStatus.generating),
          fakeMemory('m1', status: MemoryStatus.generating),
        ],
        nextCursor: null,
      );
      repository.onGet = (id) async => id == 'm2'
          ? throw const ApiError(ApiErrorCode.notFound)
          : fakeMemory(id, status: MemoryStatus.failed);
      final container = buildContainer();
      async.flushMicrotasks();

      async.elapse(generatingPollInterval);

      expect(items(container), [('m1', MemoryStatus.failed)]);
      async.elapse(generatingPollInterval * 2);
      expect(repository.getCalls, ['m2', 'm1']);
    });
  });

  test('al cerrar la pantalla deja de preguntar', () {
    fakeAsync((async) {
      repository.onList = (_) async => MemoryPage(
        items: [fakeMemory('m2', status: MemoryStatus.generating)],
        nextCursor: null,
      );
      repository.onGet = (id) async =>
          fakeMemory(id, status: MemoryStatus.generating);
      final container = buildContainer();
      async.flushMicrotasks();

      container.dispose();
      async.elapse(generatingPollInterval * 3);

      expect(repository.getCalls, isEmpty);
    });
  });
}
