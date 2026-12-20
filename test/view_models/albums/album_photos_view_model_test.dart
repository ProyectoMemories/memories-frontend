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

  group('add', () {
    test('pone las subidas en el orden de la API', () async {
      repository.onPhotos = (_) async => PhotoPage(
        items: [
          fakePhoto('abril', takenOn: const PhotoDate(2026, 4, 2)),
          fakePhoto('enero', takenOn: const PhotoDate(2026, 1, 20)),
        ],
        nextCursor: null,
      );
      final container = buildContainer();
      await loaded(container);

      notifier(container).add([
        fakePhoto('marzo', takenOn: const PhotoDate(2026, 3)),
        fakePhoto('mayo', takenOn: const PhotoDate(2026, 5, 1)),
      ]);

      expect(ids(container), ['mayo', 'abril', 'marzo', 'enero']);
    });

    test('con la misma fecha, la subida más reciente va primero', () async {
      final container = buildContainer();
      await loaded(container);

      notifier(container)
          .add([fakePhoto('nueva', createdAt: DateTime.utc(2026, 12, 16))]);

      expect(ids(container).first, 'nueva');
    });

    test(
      'si va después de lo cargado y hay más, espera a "Cargar más"',
      () async {
        repository.onPhotos = (_) async => PhotoPage(
          items: [fakePhoto('abril', takenOn: const PhotoDate(2026, 4, 2))],
          nextCursor: 'c1',
        );
        final container = buildContainer();
        await loaded(container);

        notifier(container).add([
          fakePhoto('mayo', takenOn: const PhotoDate(2026, 5, 1)),
          fakePhoto('2019', takenOn: const PhotoDate(2019, 1, 1)),
        ]);

        expect(ids(container), ['mayo', 'abril']);
      },
    );
  });

  group('replace', () {
    test('la foto editada cambia de lugar según su fecha nueva', () async {
      repository.onPhotos = (_) async => PhotoPage(
        items: [
          fakePhoto('abril', takenOn: const PhotoDate(2026, 4, 2)),
          fakePhoto('enero', takenOn: const PhotoDate(2026, 1, 20)),
        ],
        nextCursor: null,
      );
      final container = buildContainer();
      await loaded(container);

      notifier(container).replace(
        fakePhoto(
          'enero',
          takenOn: const PhotoDate(2026, 6),
          location: fakeCusco,
        ),
      );

      expect(ids(container), ['enero', 'abril']);
      final edited = container.read(albumPhotosProvider(albumId)).value!.items;
      expect(edited.first.location, fakeCusco);
    });

    test(
      'se queda aunque vaya después de lo cargado, y "Cargar más" no la repite',
      () async {
        repository.onPhotos = (cursor) async => cursor == null
            ? PhotoPage(
                items: [
                  fakePhoto('abril', takenOn: const PhotoDate(2026, 4, 2)),
                  fakePhoto('marzo', takenOn: const PhotoDate(2026, 3, 2)),
                ],
                nextCursor: 'c1',
              )
            : PhotoPage(
                items: [
                  fakePhoto('febrero', takenOn: const PhotoDate(2026, 2, 2)),
                  fakePhoto('abril', takenOn: const PhotoDate(2019, 1, 1)),
                ],
                nextCursor: null,
              );
        final container = buildContainer();
        await loaded(container);

        notifier(container)
            .replace(fakePhoto('abril', takenOn: const PhotoDate(2019, 1, 1)));
        expect(ids(container), ['marzo', 'abril']);

        await notifier(container).loadMore();
        expect(ids(container), ['marzo', 'febrero', 'abril']);
      },
    );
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

  group('orden del álbum (A4e, RN-87)', () {
    final old = fakePhoto('vieja', takenOn: const PhotoDate(2020));
    final recent = fakePhoto('nueva', takenOn: const PhotoDate(2026));

    void albumIn(PhotoOrder order) =>
        albums.onAlbum = (id) async =>
            fakeAlbum('Viaje', id: id, photoOrder: order);

    test(
      '"más antiguas primero" pone las subidas por fecha ascendente',
      () async {
        albumIn(PhotoOrder.takenAsc);
        repository.onPhotos = (_) async => PhotoPage(
          items: [fakePhoto('medio', takenOn: const PhotoDate(2023))],
          nextCursor: null,
        );
        final container = buildContainer();
        await loaded(container);

        notifier(container).add([recent, old]);

        expect(ids(container), ['vieja', 'medio', 'nueva']);
      },
    );

    test('"últimas subidas primero" pone la subida al inicio', () async {
      albumIn(PhotoOrder.uploadedDesc);
      final container = buildContainer();
      await loaded(container);

      notifier(container).add([
        fakePhoto(
          'recien',
          takenOn: const PhotoDate(1999),
          createdAt: DateTime.utc(2027),
        ),
      ]);

      expect(ids(container), ['recien', 'f2', 'f1']);
    });

    test('"personalizado": la subida va al final, sin reordenar', () async {
      albumIn(PhotoOrder.custom);
      repository.onPhotos = (_) async =>
          PhotoPage(items: [old, recent], nextCursor: null);
      final container = buildContainer();
      await loaded(container);

      notifier(container)
          .add([fakePhoto('subida', takenOn: const PhotoDate(2010))]);

      expect(ids(container), ['vieja', 'nueva', 'subida']);
    });

    test(
      '"personalizado" con más páginas: la subida llega con "Cargar más"',
      () async {
        albumIn(PhotoOrder.custom);
        repository.onPhotos = (_) async =>
            PhotoPage(items: [old], nextCursor: 'c1');
        final container = buildContainer();
        await loaded(container);

        notifier(container).add([recent]);

        expect(ids(container), ['vieja']);
      },
    );

    test('"personalizado": la foto editada se queda en su lugar', () async {
      albumIn(PhotoOrder.custom);
      repository.onPhotos = (_) async =>
          PhotoPage(items: [old, recent], nextCursor: null);
      final container = buildContainer();
      await loaded(container);

      notifier(container)
          .replace(fakePhoto('vieja', takenOn: const PhotoDate(2027)));

      expect(ids(container), ['vieja', 'nueva']);
      expect(
        container.read(albumPhotosProvider(albumId)).value!.items.first.takenOn,
        const PhotoDate(2027),
      );
    });

    test('"personalizado": "Cargar más" suma al final sin reordenar', () async {
      albumIn(PhotoOrder.custom);
      repository.onPhotos = (cursor) async => cursor == null
          ? PhotoPage(items: [old], nextCursor: 'c1')
          : PhotoPage(items: [recent, old], nextCursor: null);
      final container = buildContainer();
      await loaded(container);

      await notifier(container).loadMore();

      expect(ids(container), ['vieja', 'nueva']);
    });

    test('si el dueño cambia el modo, las fotos se piden de nuevo', () async {
      final container = buildContainer();
      await loaded(container);
      expect(repository.photoCalls, hasLength(1));

      albumIn(PhotoOrder.takenAsc);
      container.invalidate(albumProvider(albumId));
      await container.read(albumProvider(albumId).future);
      await loaded(container);

      expect(repository.photoCalls, hasLength(2));
    });

    test(
      'un cambio del álbum que no es el modo no vuelve a pedirlas',
      () async {
        final container = buildContainer();
        await loaded(container);

        container.invalidate(albumProvider(albumId));
        await container.read(albumProvider(albumId).future);
        await loaded(container);

        expect(repository.photoCalls, hasLength(1));
      },
    );

    test('photo_order_changed en "Cargar más" recarga el álbum y empieza de nuevo, sin error', () async {
      repository.onPhotos = (cursor) async => cursor == null
          ? PhotoPage(items: [old], nextCursor: 'c1')
          : throw const ApiError(ApiErrorCode.photoOrderChanged);
      final container = buildContainer();
      await loaded(container);

      albumIn(PhotoOrder.takenAsc);
      repository.onPhotos = (cursor) async => cursor == null
          ? PhotoPage(items: [old, recent], nextCursor: null)
          : throw const ApiError(ApiErrorCode.photoOrderChanged);
      await notifier(container).loadMore();
      await container.read(albumProvider(albumId).future);
      final list = await loaded(container);

      expect(list.items.map((p) => p.id), ['vieja', 'nueva']);
      expect(list.loadMoreFailed, isFalse);
      expect(albums.albumCalls, hasLength(2));
    });

    test('photo_order_changed con el mismo modo al recargar: vuelve a pedir las fotos y no se queda cargando', () async {
      repository.onPhotos = (cursor) async => cursor == null
          ? PhotoPage(items: [old], nextCursor: 'c1')
          : throw const ApiError(ApiErrorCode.photoOrderChanged);
      final container = buildContainer();
      await loaded(container);

      await notifier(container).loadMore();
      await container.read(albumProvider(albumId).future);
      final list = await loaded(container);

      expect(list.isLoadingMore, isFalse);
      expect(list.loadMoreFailed, isFalse);
      expect(repository.photoCalls.map((call) => call.$2), [null, 'c1', null]);
    });

    test('un álbum que ya no está no pide fotos', () async {
      albums.onAlbum = (_) async => throw const ApiError(ApiErrorCode.notFound);

      final list = await loaded(buildContainer());

      expect(list.items, isEmpty);
      expect(repository.photoCalls, isEmpty);
    });
  });
}
