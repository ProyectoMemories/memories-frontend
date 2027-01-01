import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';

void main() {
  late FakeAlbumsRepository repository;

  ProviderContainer buildContainer() => ProviderContainer.test(
    overrides: [
      albumsRepositoryProvider.overrideWithValue(repository),
      sessionProvider.overrideWith(
        () => FakeSessionNotifier(SessionStatus.signedIn),
      ),
    ],
  );

  setUp(() => repository = FakeAlbumsRepository());

  group('albumProvider', () {
    test('pide el álbum por id', () async {
      final container = buildContainer();
      container.listen(albumProvider('a1'), (_, _) {});

      final album = await container.read(albumProvider('a1').future);

      expect(album?.id, 'a1');
      expect(repository.albumCalls, ['a1']);
    });

    test('changeTextCount suma y no baja de 0 (A5, P2)', () async {
      repository.onAlbum = (id) async =>
          fakeAlbum('Viaje', id: id, textCount: 1);
      final container = buildContainer();
      container.listen(albumProvider('a1'), (_, _) {});
      await container.read(albumProvider('a1').future);
      final viewModel = container.read(albumProvider('a1').notifier);

      viewModel.changeTextCount(1);
      expect(container.read(albumProvider('a1')).value?.standaloneTextCount, 2);

      viewModel
        ..changeTextCount(-1)
        ..changeTextCount(-1)
        ..changeTextCount(-1);
      expect(container.read(albumProvider('a1')).value?.standaloneTextCount, 0);
    });

    test('changeMemoryCount suma y no baja de 0 (M1)', () async {
      repository.onAlbum = (id) async =>
          fakeAlbum('Viaje', id: id, memoryCount: 1);
      final container = buildContainer();
      container.listen(albumProvider('a1'), (_, _) {});
      await container.read(albumProvider('a1').future);
      final viewModel = container.read(albumProvider('a1').notifier);

      viewModel.changeMemoryCount(1);
      expect(container.read(albumProvider('a1')).value?.memoryCount, 2);

      viewModel
        ..changeMemoryCount(-1)
        ..changeMemoryCount(-1)
        ..changeMemoryCount(-1);
      expect(container.read(albumProvider('a1')).value?.memoryCount, 0);
    });

    test('404 es "no disponible" (null), sin error', () async {
      repository.onAlbum = (_) async =>
          throw const ApiError(ApiErrorCode.notFound);
      final container = buildContainer();
      container.listen(albumProvider('a1'), (_, _) {});

      expect(await container.read(albumProvider('a1').future), isNull);
    });

    test('otro error queda como error y reload vuelve a pedir', () async {
      repository.onAlbum = (_) async =>
          throw const ApiError(ApiErrorCode.network);
      final container = buildContainer();
      container.listen(albumProvider('a1'), (_, _) {});

      await expectLater(
        container.read(albumProvider('a1').future),
        throwsA(isA<ApiError>()),
      );

      repository.onAlbum = (id) async => fakeAlbum('Viaje', id: id);
      container.read(albumProvider('a1').notifier).reload();

      expect((await container.read(albumProvider('a1').future))?.id, 'a1');
      expect(repository.albumCalls, ['a1', 'a1']);
    });
  });

  group('albumNoticeProvider', () {
    test('cada pantalla toma solo su aviso, una vez', () {
      final container = buildContainer();
      final notice = container.read(albumNoticeProvider.notifier)
        ..show(albumDeletedNotice, AlbumNoticePlace.home);

      expect(notice.take(AlbumNoticePlace.album), isNull);
      expect(notice.take(AlbumNoticePlace.home), albumDeletedNotice);
      expect(notice.take(AlbumNoticePlace.home), isNull);
    });

    test('al cambiar la sesión se borra', () {
      final container = buildContainer();
      container.listen(albumNoticeProvider, (_, _) {});
      container
          .read(albumNoticeProvider.notifier)
          .show(albumCreatedNotice, AlbumNoticePlace.album);

      (container.read(sessionProvider.notifier) as FakeSessionNotifier).emit(
        SessionStatus.signedOut,
      );

      expect(container.read(albumNoticeProvider), isNull);
    });
  });
}
