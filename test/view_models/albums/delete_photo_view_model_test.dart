import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/albums/delete_photo_view_model.dart';
import 'package:memories/view_models/albums/my_albums_view_model.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';

const albumId = 'a1';

void main() {
  late FakeAlbumsRepository albums;
  late FakePhotosRepository photos;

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
      ..listen(myAlbumsProvider, (_, _) {})
      ..listen(deletePhotoProvider, (_, _) {});
    await container.read(albumProvider(albumId).future);
    await container.read(albumPhotosProvider(albumId).future);
    await container.read(myAlbumsProvider.future);
    return container;
  }

  Album album({AlbumCover? cover}) => Album(
    id: albumId,
    name: 'Viaje',
    category: const AlbumCategory.base(AlbumBaseCategory.travel),
    description: null,
    dates: null,
    role: AlbumRole.owner,
    cover: cover,
  );

  List<String> gridIds(ProviderContainer container) => [
    for (final photo
        in container.read(albumPhotosProvider(albumId)).value!.items)
      photo.id,
  ];

  setUp(() {
    albums = FakeAlbumsRepository();
    photos = FakePhotosRepository();
  });

  test('borra, la quita de la cuadrícula y avisa en el álbum', () async {
    final container = await buildContainer();

    final done = await container
        .read(deletePhotoProvider.notifier)
        .delete(album(), fakePhoto('f2'));

    expect(done, isTrue);
    expect(photos.deletes, [(albumId, 'f2')]);
    expect(gridIds(container), ['f1']);
    expect(
      container.read(albumNoticeProvider.notifier).take(AlbumNoticePlace.album),
      'Foto borrada.',
    );
  });

  test('si no era la portada, no vuelve a pedir el álbum ni Inicio', () async {
    final container = await buildContainer();
    final albumCalls = albums.albumCalls.length;
    final listCalls = albums.listCalls.length;

    await container
        .read(deletePhotoProvider.notifier)
        .delete(album(cover: const AlbumCover.photo('otra')), fakePhoto('f2'));

    expect(albums.albumCalls, hasLength(albumCalls));
    expect(albums.listCalls, hasLength(listCalls));
  });

  test('si era la portada, recarga el álbum e Inicio', () async {
    final container = await buildContainer();
    final albumCalls = albums.albumCalls.length;
    final listCalls = albums.listCalls.length;

    await container
        .read(deletePhotoProvider.notifier)
        .delete(album(cover: const AlbumCover.photo('f2')), fakePhoto('f2'));
    await container.read(albumProvider(albumId).future);
    await container.read(myAlbumsProvider.future);

    expect(albums.albumCalls, hasLength(albumCalls + 1));
    expect(albums.listCalls, hasLength(listCalls + 1));
  });

  test('un 403 se queda en la hoja con su mensaje', () async {
    photos.onDelete = (_) async =>
        throw const ApiError(ApiErrorCode.albumPermissionDenied);
    final container = await buildContainer();

    final done = await container
        .read(deletePhotoProvider.notifier)
        .delete(album(), fakePhoto('f2'));

    expect(done, isFalse);
    expect(
      container.read(deletePhotoProvider).errorMessage,
      'Solo puedes borrar las fotos que subiste.',
    );
    expect(gridIds(container), ['f2', 'f1']);
    expect(container.read(albumNoticeProvider), isNull);
  });

  test('sin conexión, el mensaje de siempre', () async {
    photos.onDelete = (_) async => throw const ApiError(ApiErrorCode.network);
    final container = await buildContainer();

    await container
        .read(deletePhotoProvider.notifier)
        .delete(album(), fakePhoto('f2'));

    expect(
      container.read(deletePhotoProvider).errorMessage,
      AuthMessages.network,
    );
    expect(container.read(deletePhotoProvider).isSending, isFalse);
  });
}
