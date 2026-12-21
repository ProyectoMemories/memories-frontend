import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';

const albumId = 'a1';

void main() {
  late FakePhotosRepository repository;
  late FakeAlbumsRepository albums;

  ProviderContainer buildContainer([
    SessionStatus session = SessionStatus.signedIn,
  ]) {
    final container = ProviderContainer.test(
      overrides: [
        photosRepositoryProvider.overrideWithValue(repository),
        albumsRepositoryProvider.overrideWithValue(albums),
        sessionProvider.overrideWith(() => FakeSessionNotifier(session)),
      ],
    );
    container.listen(albumPhotosProvider(albumId), (_, _) {});
    return container;
  }

  Future<PhotoList> loaded(ProviderContainer container) =>
      container.read(albumPhotosProvider(albumId).future);

  AlbumPhotosViewModel notifier(ProviderContainer container) =>
      container.read(albumPhotosProvider(albumId).notifier);

  List<String> ids(ProviderContainer container) => [
    for (final photo
        in container.read(albumPhotosProvider(albumId)).value!.items)
      photo.id,
  ];

  setUp(() {
    repository = FakePhotosRepository();
    albums = FakeAlbumsRepository();
  });

  test('pide la primera página del álbum', () async {
    final list = await loaded(buildContainer());

    expect(list.items.map((photo) => photo.id), ['f2', 'f1']);
    expect(list.hasMore, isFalse);
    expect(repository.photoCalls, [(albumId, null)]);
  });

  test('sin sesión no pide nada', () async {
    final list = await loaded(buildContainer(SessionStatus.signedOut));

    expect(list.items, isEmpty);
    expect(repository.photoCalls, isEmpty);
  });

  test('al entrar con otra cuenta pide de nuevo (RNF-02)', () async {
    final container = buildContainer();
    await loaded(container);

    (container.read(sessionProvider.notifier) as FakeSessionNotifier).emit(
      SessionStatus.signedOut,
    );
    expect((await loaded(container)).items, isEmpty);

    repository.onPhotos = (_) async =>
        PhotoPage(items: [fakePhoto('de-luis')], nextCursor: null);
    (container.read(sessionProvider.notifier) as FakeSessionNotifier).emit(
      SessionStatus.signedIn,
    );

    expect((await loaded(container)).items.map((p) => p.id), ['de-luis']);
  });

  group('loadMore', () {
    setUp(() {
      repository.onPhotos = (cursor) async => cursor == null
          ? PhotoPage(items: [fakePhoto('f3')], nextCursor: 'c1')
          : PhotoPage(items: [fakePhoto('f2')], nextCursor: null);
    });

    test('suma la página siguiente', () async {
      final container = buildContainer();
      await loaded(container);

      await notifier(container).loadMore();

      expect(ids(container), ['f3', 'f2']);
      expect(
        container.read(albumPhotosProvider(albumId)).value!.hasMore,
        isFalse,
      );
      expect(repository.photoCalls.last, (albumId, 'c1'));
    });

    test('un error no borra lo cargado y se puede reintentar', () async {
      final container = buildContainer();
      await loaded(container);
      repository.onPhotos = (_) async =>
          throw const ApiError(ApiErrorCode.network);

      await notifier(container).loadMore();

      final list = container.read(albumPhotosProvider(albumId)).value!;
      expect(list.items.map((p) => p.id), ['f3']);
      expect(list.loadMoreFailed, isTrue);
      expect(list.isLoadingMore, isFalse);
      expect(list.hasMore, isTrue);
    });

    test('un cursor que ya no sirve recarga desde el inicio', () async {
      final container = buildContainer();
      await loaded(container);
      repository.onPhotos = (cursor) async => cursor == null
          ? PhotoPage(items: [fakePhoto('nueva')], nextCursor: null)
          : throw const ApiError(ApiErrorCode.invalidCursor);

      await notifier(container).loadMore();
      await loaded(container);

      expect(ids(container), ['nueva']);
      expect(repository.photoCalls.last, (albumId, null));
    });

    test('un segundo toque mientras carga no pide otra vez', () async {
      final container = buildContainer();
      await loaded(container);
      final slow = Completer<PhotoPage>();
      repository.onPhotos = (_) => slow.future;

      final first = notifier(container).loadMore();
      await notifier(container).loadMore();
      slow.complete(PhotoPage(items: [fakePhoto('f2')], nextCursor: null));
      await first;

      expect(repository.photoCalls, hasLength(2));
    });
  });

  group('add (HU-32)', () {
    test('pone las subidas al final, aunque sean más antiguas', () async {
      final container = buildContainer();
      await loaded(container);

      notifier(container).add([
        fakePhoto('marzo', takenOn: const PhotoDate(2026, 3)),
        fakePhoto('1999', takenOn: const PhotoDate(1999)),
      ]);

      expect(ids(container), ['f2', 'f1', 'marzo', '1999']);
    });

    test('si hay más páginas, esperan a "Cargar más"', () async {
      repository.onPhotos = (_) async =>
          PhotoPage(items: [fakePhoto('abril')], nextCursor: 'c1');
      final container = buildContainer();
      await loaded(container);

      notifier(container).add([fakePhoto('mayo')]);

      expect(ids(container), ['abril']);
    });
  });

  group('replace', () {
    test(
      'la foto editada se queda en su lugar, con sus datos nuevos',
      () async {
        repository.onPhotos = (_) async => PhotoPage(
          items: [fakePhoto('abril'), fakePhoto('enero')],
          nextCursor: null,
        );
        final container = buildContainer();
        await loaded(container);

        notifier(container).replace(
          fakePhoto(
            'enero',
            takenOn: const PhotoDate(2027),
            location: fakeCusco,
          ),
        );

        expect(ids(container), ['abril', 'enero']);
        final edited = container
            .read(albumPhotosProvider(albumId))
            .value!
            .items;
        expect(edited.last.location, fakeCusco);
      },
    );

    test('"Cargar más" no repite una foto que ya estaba', () async {
      repository.onPhotos = (cursor) async => cursor == null
          ? PhotoPage(items: [fakePhoto('abril')], nextCursor: 'c1')
          : PhotoPage(
              items: [fakePhoto('marzo'), fakePhoto('abril')],
              nextCursor: null,
            );
      final container = buildContainer();
      await loaded(container);

      await notifier(container).loadMore();

      expect(ids(container), ['abril', 'marzo']);
    });
  });

  test('remove quita la foto borrada', () async {
    final container = buildContainer();
    await loaded(container);

    notifier(container).remove('f2');

    expect(ids(container), ['f1']);
  });

  test('add y remove con la cuadrícula ya cerrada no hacen nada', () async {
    final container = ProviderContainer.test(
      overrides: [
        photosRepositoryProvider.overrideWithValue(repository),
        albumsRepositoryProvider.overrideWithValue(albums),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    final open = container.listen(albumPhotosProvider(albumId), (_, _) {});
    await loaded(container);
    final list = notifier(container);
    // Se va del álbum mientras una subida termina (autoDispose).
    open.close();
    await container.pump();

    expect(() => list.add([fakePhoto('nueva')]), returnsNormally);
    expect(() => list.remove('f1'), returnsNormally);
    expect(() => list.replace(fakePhoto('f1')), returnsNormally);
  });

  test('un error al abrir queda en el estado para "Reintentar"', () async {
    repository.onPhotos = (_) async =>
        throw const ApiError(ApiErrorCode.network);
    final container = buildContainer();

    await expectLater(loaded(container), throwsA(isA<ApiError>()));

    repository.onPhotos = (_) async =>
        PhotoPage(items: [fakePhoto('f1')], nextCursor: null);
    notifier(container).reload();

    expect((await loaded(container)).items.map((p) => p.id), ['f1']);
  });

  group('orden del álbum (A4e, RN-89)', () {
    test('un cambio del álbum no vuelve a pedir las fotos', () async {
      final container = buildContainer();
      await loaded(container);

      container.invalidate(albumProvider(albumId));
      await container.read(albumProvider(albumId).future);
      await loaded(container);

      expect(repository.photoCalls, hasLength(1));
    });

    test(
      'photo_order_changed en "Cargar más" empieza de nuevo, sin error',
      () async {
        repository.onPhotos = (cursor) async => cursor == null
            ? PhotoPage(items: [fakePhoto('vieja')], nextCursor: 'c1')
            : throw const ApiError(ApiErrorCode.photoOrderChanged);
        final container = buildContainer();
        await loaded(container);

        repository.onPhotos = (cursor) async => cursor == null
            ? PhotoPage(
                items: [fakePhoto('nueva'), fakePhoto('vieja')],
                nextCursor: null,
              )
            : throw const ApiError(ApiErrorCode.photoOrderChanged);
        await notifier(container).loadMore();
        final list = await loaded(container);

        expect(list.items.map((p) => p.id), ['nueva', 'vieja']);
        expect(list.isLoadingMore, isFalse);
        expect(list.loadMoreFailed, isFalse);
      },
    );
  });
}
