import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photo_saver.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/download_photo_view_model.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';

const albumId = 'a1';

void main() {
  late FakePhotosRepository photos;
  late FakePhotoSaver saver;
  final photo = fakePhoto('0193f1a2-b3c4-7d5e-8f60-718293a4b5c6');
  final args = (albumId: albumId, photoId: photo.id);

  Future<ProviderContainer> buildContainer() async {
    final container = ProviderContainer.test(
      overrides: [
        photosRepositoryProvider.overrideWithValue(photos),
        photoSaverProvider.overrideWithValue(saver),
        albumsRepositoryProvider.overrideWithValue(FakeAlbumsRepository()),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    // Como en la app: "Foto" tiene la lista abierta debajo.
    container
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(downloadPhotoProvider(args), (_, _) {});
    await container.read(albumPhotosProvider(albumId).future);
    return container;
  }

  Future<String?> download(ProviderContainer container) =>
      container.read(downloadPhotoProvider(args).notifier).download(photo);

  String? notice(ProviderContainer container) =>
      container.read(albumNoticeProvider.notifier).take(AlbumNoticePlace.photo);

  setUp(() {
    photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(items: [photo], nextCursor: null);
    saver = FakePhotoSaver();
  });

  test('en Android la guarda con su nombre y avisa', () async {
    final container = await buildContainer();

    expect(await download(container), isNull);

    expect(photos.downloads, [(albumId, photo.id)]);
    final (bytes, name, type) = saver.saved.single;
    expect(bytes, [1, 2, 3]);
    expect(name, 'memories-2026-03-12-0193f1a2.jpg');
    expect(type, 'image/jpeg');
    expect(notice(container), photoSavedNotice);
    expect(container.read(downloadPhotoProvider(args)), isFalse);
  });

  test('en web avisa "Foto descargada."', () async {
    saver = FakePhotoSaver(savesToGallery: false);
    final container = await buildContainer();

    await download(container);

    expect(notice(container), photoDownloadedNotice);
  });

  test('mientras baja no se puede tocar otra vez', () async {
    final gate = Completer<ApiFile>();
    photos.onDownload = (_) => gate.future;
    final container = await buildContainer();

    final first = download(container);
    expect(container.read(downloadPhotoProvider(args)), isTrue);
    expect(await download(container), isNull);
    gate.complete((bytes: Uint8List(1), contentType: 'image/png'));
    await first;

    expect(photos.downloads, hasLength(1));
    expect(container.read(downloadPhotoProvider(args)), isFalse);
  });

  test('si la foto ya no está, avisa y recarga la lista', () async {
    photos.onDownload = (_) async =>
        throw const ApiError(ApiErrorCode.notFound);
    final container = await buildContainer();
    final before = photos.photoCalls.length;

    expect(await download(container), isNull);

    expect(notice(container), photoGoneNotice);
    await container.read(albumPhotosProvider(albumId).future);
    expect(photos.photoCalls.length, greaterThan(before));
    expect(saver.saved, isEmpty);
  });

  test('sin red, el mensaje de la descarga', () async {
    photos.onDownload = (_) async => throw const ApiError(ApiErrorCode.network);
    final container = await buildContainer();

    expect(await download(container), downloadNetworkMessage);
    expect(notice(container), isNull);
  });

  test('otro error de la API, el mensaje general', () async {
    photos.onDownload = (_) async => throw const ApiError(ApiErrorCode.unknown);
    final container = await buildContainer();

    expect(await download(container), AuthMessages.unexpected);
  });

  for (final (problem, message) in [
    (PhotoSaveProblem.denied, saveDeniedMessage),
    (PhotoSaveProblem.noSpace, saveNoSpaceMessage),
  ]) {
    test('si el teléfono no la guarda (${problem.name}), lo dice', () async {
      saver.error = PhotoSaveError(problem);
      final container = await buildContainer();

      expect(await download(container), message);
      expect(notice(container), isNull);
      expect(container.read(downloadPhotoProvider(args)), isFalse);
    });
  }

  test(
    'un fallo inesperado al guardar se reporta y da el mensaje general',
    () async {
      final reported = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previousOnError);
      saver.error = StateError('gal');
      final container = await buildContainer();

      expect(await download(container), AuthMessages.unexpected);
      expect(reported.single.exception, isA<StateError>());
      expect(notice(container), isNull);
      expect(container.read(downloadPhotoProvider(args)), isFalse);
    },
  );
}
