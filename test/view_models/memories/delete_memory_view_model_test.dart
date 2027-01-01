import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/memories/album_memories_view_model.dart';
import 'package:memories/view_models/memories/delete_memory_view_model.dart';
import 'package:memories/view_models/memories/memory_view_model.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import '../albums/albums_fakes.dart';
import 'memories_fakes.dart';

const args = (albumId: 'a1', memoryId: 'm1');

void main() {
  late FakeMemoriesRepository repository;
  late FakeAlbumsRepository albums;

  /// Como en la app: el álbum y su lista abiertos debajo del visor.
  Future<ProviderContainer> buildContainer() async {
    final container = ProviderContainer.test(
      overrides: [
        memoriesRepositoryProvider.overrideWithValue(repository),
        albumsRepositoryProvider.overrideWithValue(albums),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumProvider('a1'), (_, _) {})
      ..listen(albumMemoriesProvider('a1'), (_, _) {})
      ..listen(memoryProvider(args), (_, _) {})
      ..listen(deleteMemoryProvider(args), (_, _) {});
    await container.read(albumProvider('a1').future);
    await container.read(albumMemoriesProvider('a1').future);
    await container.read(memoryProvider(args).future);
    return container;
  }

  Future<bool> delete(ProviderContainer container) =>
      container.read(deleteMemoryProvider(args).notifier).delete();

  List<String> listed(ProviderContainer container) => [
    for (final memory
        in container.read(albumMemoriesProvider('a1')).value!.items)
      memory.id,
  ];

  setUp(() {
    repository = FakeMemoriesRepository();
    albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum(
        'Viaje',
        id: id,
        // La API ya no lo cuenta después de borrarlo.
        memoryCount: 2 - repository.deleteCalls.length,
      );
  });

  test('lo elimina: sale de la lista, recarga el contador y avisa', () async {
    final container = await buildContainer();
    final albumGets = albums.albumCalls.length;

    expect(await delete(container), isTrue);
    await container.read(albumProvider('a1').future);

    // Vuelve a pedir el álbum (design §5): uno que falló no estaba contado.
    expect(albums.albumCalls.length, albumGets + 1);
    expect(repository.deleteCalls, [('a1', 'm1')]);
    expect(listed(container), ['m2']);
    expect(container.read(albumProvider('a1')).value!.memoryCount, 1);
    expect(
      container
          .read(albumNoticeProvider.notifier)
          .take(AlbumNoticePlace.memories),
      memoryDeletedNotice,
    );
  });

  test('uno que se generaba y falla hace recargar el contador', () async {
    final container = await buildContainer();
    final list = container.read(albumMemoriesProvider('a1').notifier)
      ..replaced(fakeMemory('m1', status: MemoryStatus.generating));
    final albumGets = albums.albumCalls.length;

    list.replaced(fakeMemory('m1', status: MemoryStatus.failed));
    await container.read(albumProvider('a1').future);

    expect(albums.albumCalls.length, albumGets + 1);
  });

  test('si otro ya lo había borrado (404), lo da por eliminado', () async {
    repository.onDelete = (_) async =>
        throw const ApiError(ApiErrorCode.notFound);
    final container = await buildContainer();

    expect(await delete(container), isTrue);
    expect(listed(container), ['m2']);
  });

  test('sin permiso (403): lo dice y recarga el visor y el álbum', () async {
    repository.onDelete = (_) async =>
        throw const ApiError(ApiErrorCode.albumPermissionDenied);
    final container = await buildContainer();
    final gets = repository.getCalls.length;
    final albumGets = albums.albumCalls.length;

    expect(await delete(container), isFalse);
    await container.pump();

    expect(
      container.read(deleteMemoryProvider(args)).errorMessage,
      deleteMemoryDeniedMessage,
    );
    expect(listed(container), ['m2', 'm1']);
    expect(repository.getCalls.length, gets + 1);
    expect(albums.albumCalls.length, albumGets + 1);
  });

  test('sin red: lo dice y no toca la lista', () async {
    repository.onDelete = (_) async =>
        throw const ApiError(ApiErrorCode.network);
    final container = await buildContainer();

    expect(await delete(container), isFalse);

    expect(container.read(deleteMemoryProvider(args)).errorMessage, isNotNull);
    expect(container.read(albumProvider('a1')).value!.memoryCount, 2);
  });

  test('mientras elimina no se puede tocar otra vez', () async {
    final container = await buildContainer();

    final first = delete(container);
    expect(container.read(deleteMemoryProvider(args)).isSending, isTrue);
    expect(await delete(container), isFalse);
    await first;

    expect(repository.deleteCalls, hasLength(1));
  });
}
