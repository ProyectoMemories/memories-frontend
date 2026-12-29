import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/memories/album_memories_view_model.dart';
import 'package:memories/view_models/memories/memory_view_model.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'memories_fakes.dart';

const args = (albumId: 'a1', memoryId: 'm1');

void main() {
  late FakeMemoriesRepository repository;

  ProviderContainer buildContainer() {
    final container = ProviderContainer.test(
      overrides: [
        memoriesRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(memoryProvider(args), (_, _) {})
      ..listen(albumMemoriesProvider('a1'), (_, _) {});
    return container;
  }

  Memory? memoryOf(ProviderContainer container) =>
      container.read(memoryProvider(args)).value;

  setUp(() => repository = FakeMemoriesRepository());

  test('trae el recuerdo listo y no vuelve a preguntar', () {
    fakeAsync((async) {
      final container = buildContainer();
      async.flushMicrotasks();

      expect(memoryOf(container)?.isReady, isTrue);
      async.elapse(generatingMemoryPollInterval * 3);
      expect(repository.getCalls, ['m1']);
    });
  });

  test('404 es "no disponible" (null), sin error (D60)', () async {
    repository.onGet = (_) async => throw const ApiError(ApiErrorCode.notFound);
    final container = buildContainer();

    expect(await container.read(memoryProvider(args).future), isNull);
  });

  test(
    'un error de red queda como AsyncError y reload vuelve a pedir',
    () async {
      var fail = true;
      repository.onGet = (id) async =>
          fail ? throw const ApiError(ApiErrorCode.network) : fakeMemory(id);
      final container = buildContainer();
      await expectLater(
        container.read(memoryProvider(args).future),
        throwsA(isA<ApiError>()),
      );

      fail = false;
      container.read(memoryProvider(args).notifier).reload();

      expect(await container.read(memoryProvider(args).future), isNotNull);
    },
  );

  test('mientras se genera pregunta cada 2 s, y al quedar listo avisa a la '
      'lista y para', () {
    fakeAsync((async) {
      var calls = 0;
      repository.onList = (_) async => MemoryPage(
        items: [fakeMemory('m1', status: MemoryStatus.generating)],
        nextCursor: null,
      );
      repository.onGet = (id) async => fakeMemory(
        id,
        status: ++calls < 3 ? MemoryStatus.generating : MemoryStatus.ready,
      );
      final container = buildContainer();
      async.flushMicrotasks();
      expect(memoryOf(container)?.isGenerating, isTrue);

      async.elapse(generatingMemoryPollInterval);
      expect(memoryOf(container)?.isGenerating, isTrue);
      async.elapse(generatingMemoryPollInterval);
      expect(memoryOf(container)?.isReady, isTrue);
      final list = container.read(albumMemoriesProvider('a1')).value!;
      expect(list.items.single.isReady, isTrue);

      final asked = repository.getCalls.length;
      async.elapse(generatingMemoryPollInterval * 3);
      // La lista ya no pregunta: no queda ninguno generándose.
      expect(repository.getCalls, hasLength(asked));
    });
  });

  test('si falla, lo muestra y para', () {
    fakeAsync((async) {
      repository.onGet = (id) async => repository.getCalls.length == 1
          ? fakeMemory(id, status: MemoryStatus.generating)
          : fakeMemory(id, status: MemoryStatus.failed);
      final container = buildContainer();
      async.flushMicrotasks();

      async.elapse(generatingMemoryPollInterval);

      expect(memoryOf(container)?.status, MemoryStatus.failed);
      async.elapse(generatingMemoryPollInterval * 3);
      expect(repository.getCalls, hasLength(2));
    });
  });

  test('si lo borran mientras se genera, queda no disponible', () {
    fakeAsync((async) {
      repository.onGet = (id) async => repository.getCalls.length == 1
          ? fakeMemory(id, status: MemoryStatus.generating)
          : throw const ApiError(ApiErrorCode.notFound);
      final container = buildContainer();
      async.flushMicrotasks();

      async.elapse(generatingMemoryPollInterval);

      expect(container.read(memoryProvider(args)).hasValue, isTrue);
      expect(memoryOf(container), isNull);
    });
  });

  test('al cerrar la pantalla deja de preguntar', () {
    fakeAsync((async) {
      repository.onGet = (id) async =>
          fakeMemory(id, status: MemoryStatus.generating);
      final container = buildContainer();
      async.flushMicrotasks();

      container.dispose();
      async.elapse(generatingMemoryPollInterval * 3);

      expect(repository.getCalls, ['m1']);
    });
  });
}
