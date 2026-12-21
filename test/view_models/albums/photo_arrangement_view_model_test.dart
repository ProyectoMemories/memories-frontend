import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/albums/photo_arrangement_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';

const albumId = 'a1';

void main() {
  late FakePhotosRepository photos;

  Future<ProviderContainer> buildContainer() async {
    final container = ProviderContainer.test(
      overrides: [
        photosRepositoryProvider.overrideWithValue(photos),
        albumsRepositoryProvider.overrideWithValue(FakeAlbumsRepository()),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(photoArrangementProvider(albumId), (_, _) {});
    await container.read(albumPhotosProvider(albumId).future);
    return container;
  }

  PhotoArrangementViewModel vm(ProviderContainer container) =>
      container.read(photoArrangementProvider(albumId).notifier);

  PhotoArrangement stateOf(ProviderContainer container) =>
      container.read(photoArrangementProvider(albumId));

  List<String> shown(ProviderContainer container) => [
    for (final photo in stateOf(
      container,
    ).arrange(container.read(albumPhotosProvider(albumId)).value!.items))
      photo.id,
  ];

  setUp(() {
    photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(
        items: [fakePhoto('a'), fakePhoto('b'), fakePhoto('c')],
        nextCursor: null,
      );
  });

  test('mover arma el borrador; volver al orden de antes lo quita', () async {
    final container = await buildContainer();

    vm(container).move(2, 0);
    expect(shown(container), ['c', 'a', 'b']);
    expect(stateOf(container).isDirty, isTrue);

    vm(container).move(0, 2);
    expect(stateOf(container).isDirty, isFalse);
  });

  test('fuera de rango no hace nada', () async {
    final container = await buildContainer();

    vm(container).move(0, 3);
    vm(container).move(-1, 0);

    expect(stateOf(container).isDirty, isFalse);
  });

  test('arrange: lo que no está en el borrador va al final; lo borrado no '
      'está', () {
    const arrangement = PhotoArrangement(draftIds: ['c', 'x', 'a']);

    final ids = [
      for (final photo in arrangement.arrange([
        fakePhoto('a'),
        fakePhoto('c'),
        fakePhoto('nueva'),
      ]))
        photo.id,
    ];

    expect(ids, ['c', 'a', 'nueva']);
  });

  test('descartar vuelve al orden guardado', () async {
    final container = await buildContainer();
    vm(container).move(2, 0);

    vm(container).discard();

    expect(shown(container), ['a', 'b', 'c']);
  });

  test('guardar pide todas las páginas y manda lo movido y después el '
      'resto', () async {
    photos.onPhotos = (cursor) async => cursor == null
        ? PhotoPage(items: [fakePhoto('a'), fakePhoto('b')], nextCursor: 'c1')
        : PhotoPage(items: [fakePhoto('c')], nextCursor: null);
    final container = await buildContainer();
    vm(container).move(1, 0);

    await vm(container).save();

    expect(photos.arrangements.single.$2, ['b', 'a', 'c']);
    expect(stateOf(container).isDirty, isFalse);
    // Lo cargado queda en el orden nuevo sin volver a pedirlo: no se ve un
    // momento el de antes.
    expect(shown(container), ['b', 'a']);
    expect(photos.photoCalls.where((call) => call.$2 == null), hasLength(2));
    expect(container.read(albumNoticeProvider)?.text, photoOrderSavedNotice);
  });

  test('si alguien guardó otro orden mientras se pedían, empieza de '
      'nuevo', () async {
    var calls = 0;
    final container = await buildContainer();
    photos.onPhotos = (cursor) async {
      calls++;
      if (calls == 1) throw const ApiError(ApiErrorCode.photoOrderChanged);
      return PhotoPage(
        items: [fakePhoto('a'), fakePhoto('b'), fakePhoto('c')],
        nextCursor: null,
      );
    };
    vm(container).move(2, 0);

    await vm(container).save();

    expect(photos.arrangements.single.$2, ['c', 'a', 'b']);
  });

  test('409 photo_order_outdated: deja el borrador con el mensaje', () async {
    photos.onArrange = (_) async =>
        throw const ApiError(ApiErrorCode.photoOrderOutdated);
    final container = await buildContainer();
    vm(container).move(2, 0);

    await vm(container).save();

    expect(stateOf(container).draftIds, ['c', 'a', 'b']);
    expect(stateOf(container).errorMessage, photosChangedWhileArranging);
    expect(stateOf(container).isSaving, isFalse);
  });

  test('403: avisa y quita el borrador', () async {
    photos.onArrange = (_) async =>
        throw const ApiError(ApiErrorCode.albumPermissionDenied);
    final container = await buildContainer();
    vm(container).move(2, 0);

    await vm(container).save();

    expect(stateOf(container).isDirty, isFalse);
    expect(container.read(albumNoticeProvider)?.text, cannotArrangeNotice);
  });

  test('si siguen reordenando, se rinde después de 3 reintentos', () async {
    final container = await buildContainer();
    photos.onPhotos = (_) async =>
        throw const ApiError(ApiErrorCode.photoOrderChanged);
    vm(container).move(2, 0);

    await vm(container).save();

    expect(photos.arrangements, isEmpty);
    expect(stateOf(container).isDirty, isTrue);
    expect(stateOf(container).errorMessage, isNotNull);
    // La carga del álbum y 4 intentos.
    expect(photos.photoCalls, hasLength(5));
  });

  test('404: quita el borrador y recarga el álbum', () async {
    photos.onArrange = (_) async => throw const ApiError(ApiErrorCode.notFound);
    final albums = FakeAlbumsRepository();
    final container = ProviderContainer.test(
      overrides: [
        photosRepositoryProvider.overrideWithValue(photos),
        albumsRepositoryProvider.overrideWithValue(albums),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumProvider(albumId), (_, _) {})
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(photoArrangementProvider(albumId), (_, _) {});
    await container.read(albumProvider(albumId).future);
    await container.read(albumPhotosProvider(albumId).future);
    vm(container).move(2, 0);

    await vm(container).save();
    await container.read(albumProvider(albumId).future);

    expect(stateOf(container).isDirty, isFalse);
    expect(albums.albumCalls, hasLength(2));
  });

  test('sin conexión: mensaje general y el borrador sigue', () async {
    photos.onArrange = (_) async => throw const ApiError(ApiErrorCode.network);
    final container = await buildContainer();
    vm(container).move(2, 0);

    await vm(container).save();

    expect(stateOf(container).isDirty, isTrue);
    expect(stateOf(container).errorMessage, isNotNull);
  });

  test('sin cambios, guardar no llama a la API', () async {
    final container = await buildContainer();

    await vm(container).save();

    expect(photos.arrangements, isEmpty);
  });
}
