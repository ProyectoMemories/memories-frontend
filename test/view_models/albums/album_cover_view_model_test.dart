import 'dart:async';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photo_picker.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_cover_view_model.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/albums/my_albums_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';

const albumId = 'a1';

void main() {
  // evict usa el imageCache de Flutter.
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAlbumsRepository albums;
  late FakePhotosRepository photos;
  late FakePhotoPicker picker;

  Future<ProviderContainer> buildContainer() async {
    final container = ProviderContainer.test(
      overrides: [
        albumsRepositoryProvider.overrideWithValue(albums),
        photosRepositoryProvider.overrideWithValue(photos),
        photoPickerProvider.overrideWithValue(picker),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumProvider(albumId), (_, _) {})
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(myAlbumsProvider, (_, _) {})
      ..listen(albumCoverProvider(albumId), (_, _) {});
    await container.read(albumProvider(albumId).future);
    await container.read(albumPhotosProvider(albumId).future);
    await container.read(myAlbumsProvider.future);
    return container;
  }

  AlbumCoverViewModel vm(ProviderContainer container) =>
      container.read(albumCoverProvider(albumId).notifier);

  String? notice(ProviderContainer container, AlbumNoticePlace place) =>
      container.read(albumNoticeProvider.notifier).take(place);

  /// Pone la portada vieja en el imageCache, como si ya se hubiera visto.
  ImageProvider cacheOldCover() {
    final image = photos.cover(albumId);
    PaintingBinding.instance.imageCache.putIfAbsent(
      image,
      () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
    );
    return image;
  }

  Future<void> expectAlbumAndHomeReloaded(
    ProviderContainer container,
    int albumCalls,
    int listCalls,
  ) async {
    await container.read(albumProvider(albumId).future);
    await container.read(myAlbumsProvider.future);
    expect(albums.albumCalls, hasLength(albumCalls + 1));
    expect(albums.listCalls, hasLength(listCalls + 1));
  }

  setUp(() {
    albums = FakeAlbumsRepository();
    photos = FakePhotosRepository()
      ..onSetCover = ((photoId) async => fakeAlbum('Viaje', id: albumId))
      ..onUploadCover = ((_) async => fakeAlbum('Viaje', id: albumId));
    picker = FakePhotoPicker();
    PaintingBinding.instance.imageCache.clear();
  });

  test('elegir una foto: la manda, recarga, avisa y saca la vieja', () async {
    final container = await buildContainer();
    final old = cacheOldCover();
    final (albumCalls, listCalls) = (
      albums.albumCalls.length,
      albums.listCalls.length,
    );

    expect(await vm(container).choose('f2'), isTrue);

    expect(photos.coverChoices, [(albumId, 'f2')]);
    expect(notice(container, AlbumNoticePlace.album), 'Portada actualizada.');
    expect(PaintingBinding.instance.imageCache.containsKey(old), isFalse);
    await expectAlbumAndHomeReloaded(container, albumCalls, listCalls);
  });

  test('desde "Foto", el aviso se ve en la foto', () async {
    final container = await buildContainer();

    await vm(container).choose('f2', place: AlbumNoticePlace.photo);

    expect(notice(container, AlbumNoticePlace.photo), 'Portada actualizada.');
  });

  test('subir una imagen: la sube como portada, no como foto', () async {
    picker.one = fakePicked('portada.jpg');
    final container = await buildContainer();
    final old = cacheOldCover();

    expect(await vm(container).upload(), isTrue);

    expect(photos.coverUploads.single.$2.name, 'portada.jpg');
    expect(photos.uploads, isEmpty);
    expect(notice(container, AlbumNoticePlace.album), 'Portada actualizada.');
    expect(PaintingBinding.instance.imageCache.containsKey(old), isFalse);
  });

  test('si se cancela la galería, no pasa nada', () async {
    final container = await buildContainer();

    expect(await vm(container).upload(), isFalse);

    expect(photos.coverUploads, isEmpty);
    expect(container.read(albumCoverProvider(albumId)).errorMessage, isNull);
  });

  test('un SVG no se sube: la hoja dice por qué', () async {
    picker.rejected = ['logo.svg'];
    final container = await buildContainer();

    expect(await vm(container).upload(), isFalse);

    expect(photos.coverUploads, isEmpty);
    expect(
      container.read(albumCoverProvider(albumId)).errorMessage,
      '«logo.svg» no se agregó: solo se aceptan fotos JPEG, PNG o WebP.',
    );
  });

  test('quitar: sin confirmar, recarga y avisa', () async {
    final container = await buildContainer();
    final (albumCalls, listCalls) = (
      albums.albumCalls.length,
      albums.listCalls.length,
    );

    expect(await vm(container).remove(), isTrue);

    expect(photos.coverRemovals, [albumId]);
    expect(notice(container, AlbumNoticePlace.album), 'Portada quitada.');
    await expectAlbumAndHomeReloaded(container, albumCalls, listCalls);
  });

  for (final (code, message) in [
    (ApiErrorCode.photoTooLarge, 'Pesa más de 5 MB.'),
    (ApiErrorCode.unsupportedPhotoType, 'No es JPEG, PNG ni WebP.'),
    (
      ApiErrorCode.albumPermissionDenied,
      'Solo el dueño puede cambiar la portada.',
    ),
  ]) {
    test('al subir, ${code.name} queda en la hoja', () async {
      picker.one = fakePicked('portada.jpg');
      photos.onUploadCover = (_) async => throw ApiError(code);
      final container = await buildContainer();

      expect(await vm(container).upload(), isFalse);

      final state = container.read(albumCoverProvider(albumId));
      expect(state.errorMessage, message);
      expect(state.isSending, isFalse);
      expect(container.read(albumNoticeProvider), isNull);
    });
  }

  test('una foto que ya no está: lo dice y recarga la cuadrícula', () async {
    photos.onSetCover = (_) async =>
        throw const ApiError(ApiErrorCode.notFound);
    final container = await buildContainer();
    final photoCalls = photos.photoCalls.length;

    expect(await vm(container).choose('borrada'), isFalse);
    await container.read(albumPhotosProvider(albumId).future);

    expect(
      container.read(albumCoverProvider(albumId)).errorMessage,
      'Esa foto ya no está en el álbum.',
    );
    expect(photos.photoCalls, hasLength(photoCalls + 1));
  });
}
