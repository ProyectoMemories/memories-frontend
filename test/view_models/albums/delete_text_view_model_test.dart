import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/descriptions_repository.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_texts_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/albums/delete_text_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';
import 'texts_fakes.dart';

const albumId = 'a1';

void main() {
  late FakeDescriptionsRepository texts;
  late FakePhotosRepository photos;
  late FakeAlbumsRepository albums;
  final photoText = fakeText('d1', photoId: 'f1');
  final photo = fakePhoto('f1', description: photoText);

  Future<ProviderContainer> buildContainer() async {
    final container = ProviderContainer.test(
      overrides: [
        descriptionsRepositoryProvider.overrideWithValue(texts),
        photosRepositoryProvider.overrideWithValue(photos),
        albumsRepositoryProvider.overrideWithValue(albums),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumProvider(albumId), (_, _) {})
      ..listen(albumTextsProvider(albumId), (_, _) {})
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(deleteTextProvider, (_, _) {});
    await container.read(albumProvider(albumId).future);
    await container.read(albumTextsProvider(albumId).future);
    await container.read(albumPhotosProvider(albumId).future);
    return container;
  }

  DeleteTextViewModel vm(ProviderContainer c) =>
      c.read(deleteTextProvider.notifier);

  String? notice(ProviderContainer c, AlbumNoticePlace place) =>
      c.read(albumNoticeProvider.notifier).take(place);

  setUp(() {
    texts = FakeDescriptionsRepository();
    photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(items: [photo], nextCursor: null);
    albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, textCount: 2);
  });

  test('un texto suelto sale de la lista y baja el conteo', () async {
    final c = await buildContainer();

    expect(await vm(c).delete(albumId, fakeText('t2')), isTrue);

    expect(texts.deleteCalls, [(albumId, 't2')]);
    final items = c.read(albumTextsProvider(albumId)).value!.items;
    expect(items.map((text) => text.id), ['t1']);
    expect(c.read(albumProvider(albumId)).value!.standaloneTextCount, 1);
    expect(notice(c, AlbumNoticePlace.album), textDeletedNotice);
  });

  test('el de una foto la deja sin texto', () async {
    final c = await buildContainer();

    expect(await vm(c).delete(albumId, photoText, photo: photo), isTrue);

    final saved = c.read(albumPhotosProvider(albumId)).value!.items.single;
    expect(saved.description, isNull);
    expect(c.read(albumProvider(albumId)).value!.standaloneTextCount, 2);
    expect(notice(c, AlbumNoticePlace.photo), textDeletedNotice);
  });

  test('404 cuenta como borrado y recarga la lista', () async {
    texts.onDelete = (_) async => throw const ApiError(ApiErrorCode.notFound);
    final c = await buildContainer();

    expect(await vm(c).delete(albumId, fakeText('t2')), isTrue);

    await c.read(albumTextsProvider(albumId).future);
    expect(texts.listCalls, hasLength(2));
  });

  test('404 en el de una foto: recarga las fotos', () async {
    texts.onDelete = (_) async => throw const ApiError(ApiErrorCode.notFound);
    final c = await buildContainer();

    expect(await vm(c).delete(albumId, photoText, photo: photo), isTrue);

    expect(notice(c, AlbumNoticePlace.photo), textDeletedNotice);
    await c.read(albumPhotosProvider(albumId).future);
    expect(photos.photoCalls, hasLength(2));
  });

  test('404 en un texto suelto: también recarga el conteo', () async {
    texts.onDelete = (_) async => throw const ApiError(ApiErrorCode.notFound);
    final c = await buildContainer();

    expect(await vm(c).delete(albumId, fakeText('t2')), isTrue);

    await c.read(albumProvider(albumId).future);
    expect(albums.albumCalls, hasLength(2));
  });

  test('403: queda abierta con su mensaje', () async {
    texts.onDelete = (_) async =>
        throw const ApiError(ApiErrorCode.albumPermissionDenied);
    final c = await buildContainer();

    expect(await vm(c).delete(albumId, fakeText('t2')), isFalse);

    expect(c.read(deleteTextProvider).errorMessage, deleteTextDeniedMessage);
    expect(c.read(albumTextsProvider(albumId)).value!.items, hasLength(2));
  });
}
