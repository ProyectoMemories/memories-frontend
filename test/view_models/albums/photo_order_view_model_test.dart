import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/albums/photo_order_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';

const albumId = 'a1';

void main() {
  late FakeAlbumsRepository albums;
  late FakePhotosRepository photos;
  var order = PhotoOrder.takenDesc;

  Future<ProviderContainer> buildContainer() async {
    final container = ProviderContainer.test(
      overrides: [
        albumsRepositoryProvider.overrideWithValue(albums),
        photosRepositoryProvider.overrideWithValue(photos),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumProvider(albumId), (_, _) {})
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(photoOrderProvider(albumId), (_, _) {});
    await container.read(albumPhotosProvider(albumId).future);
    return container;
  }

  PhotoOrderViewModel vm(ProviderContainer container) =>
      container.read(photoOrderProvider(albumId).notifier);

  setUp(() {
    order = PhotoOrder.takenDesc;
    albums = FakeAlbumsRepository()
      ..onAlbum = ((id) async => fakeAlbum('Viaje', id: id, photoOrder: order))
      ..onUpdate = (id, changes) async {
        order = changes.photoOrder!;
        return fakeAlbum('Viaje', id: id, photoOrder: order);
      };
    photos = FakePhotosRepository();
  });

  test('cambia el modo, recarga el álbum y las fotos, y avisa', () async {
    final container = await buildContainer();

    final done = await vm(container)
        .choose(PhotoOrder.takenAsc, current: PhotoOrder.takenDesc);

    expect(done, isTrue);
    expect(albums.updates.single.$2.photoOrder, PhotoOrder.takenAsc);
    final album = await container.read(albumProvider(albumId).future);
    expect(album!.photoOrder, PhotoOrder.takenAsc);
    await container.read(albumPhotosProvider(albumId).future);
    expect(photos.photoCalls, hasLength(2));
    expect(
      container.read(albumNoticeProvider.notifier).take(AlbumNoticePlace.album),
      photoOrderChangedNotice,
    );
  });

  test('el mismo modo no llama a la API', () async {
    final container = await buildContainer();

    final done = await vm(container)
        .choose(PhotoOrder.takenDesc, current: PhotoOrder.takenDesc);

    expect(done, isTrue);
    expect(albums.updates, isEmpty);
  });

  test('mientras espera, un segundo toque no hace nada', () async {
    final container = await buildContainer();
    final slow = Completer<Album>();
    albums.onUpdate = (_, _) => slow.future;

    final first = vm(container)
        .choose(PhotoOrder.takenAsc, current: PhotoOrder.takenDesc);
    expect(container.read(photoOrderProvider(albumId)).isSending, isTrue);
    expect(
      await vm(container)
          .choose(PhotoOrder.custom, current: PhotoOrder.takenDesc),
      isFalse,
    );
    slow.complete(fakeAlbum('Viaje', id: albumId));
    await first;

    expect(albums.updates, hasLength(1));
  });

  for (final (code, message) in [
    (ApiErrorCode.albumPermissionDenied, photoOrderDeniedMessage),
    (ApiErrorCode.notFound, 'Este álbum ya no está disponible.'),
    (
      ApiErrorCode.network,
      'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.',
    ),
  ]) {
    test(
      '${code.name}: la hoja queda abierta con "$message" y recarga',
      () async {
        final container = await buildContainer();
        albums.onUpdate = (_, _) async => throw ApiError(code);

        final done = await vm(container)
            .choose(PhotoOrder.custom, current: PhotoOrder.takenDesc);

        expect(done, isFalse);
        expect(
          container.read(photoOrderProvider(albumId)).errorMessage,
          message,
        );
        await container.read(albumProvider(albumId).future);
        expect(albums.albumCalls, hasLength(2));
      },
    );
  }
}
