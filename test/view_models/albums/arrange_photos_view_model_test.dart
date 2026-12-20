import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/albums/arrange_photos_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';

const albumId = 'a1';

void main() {
  late FakeAlbumsRepository albums;
  late FakePhotosRepository photos;

  ProviderContainer buildContainer() {
    final container = ProviderContainer.test(
      overrides: [
        albumsRepositoryProvider.overrideWithValue(albums),
        photosRepositoryProvider.overrideWithValue(photos),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container.listen(arrangePhotosProvider(albumId), (_, _) {});
    return container;
  }

  Future<ArrangeState> loaded(ProviderContainer container) =>
      container.read(arrangePhotosProvider(albumId).future);

  ArrangeState stateOf(ProviderContainer container) =>
      container.read(arrangePhotosProvider(albumId)).value!;

  ArrangePhotosViewModel vm(ProviderContainer container) =>
      container.read(arrangePhotosProvider(albumId).notifier);

  String? notice(ProviderContainer container) =>
      container.read(albumNoticeProvider.notifier).take(AlbumNoticePlace.album);

  setUp(() {
    albums = FakeAlbumsRepository();
    photos = FakePhotosRepository()
      ..onPhotos = (cursor) async => switch (cursor) {
        null => PhotoPage(
          items: [fakePhoto('a'), fakePhoto('b')],
          nextCursor: 'c1',
        ),
        _ => PhotoPage(items: [fakePhoto('c')], nextCursor: null),
      };
  });

  test('carga todas las páginas, sin cambios', () async {
    final state = await loaded(buildContainer());

    expect(state.ids, ['a', 'b', 'c']);
    expect(state.isDirty, isFalse);
    expect(photos.photoCalls.map((call) => call.$2), [null, 'c1']);
  });

  test('una foto que llega en dos páginas queda una vez', () async {
    photos.onPhotos = (cursor) async => cursor == null
        ? PhotoPage(items: [fakePhoto('a'), fakePhoto('b')], nextCursor: 'c1')
        : PhotoPage(items: [fakePhoto('b'), fakePhoto('c')], nextCursor: null);

    expect((await loaded(buildContainer())).ids, ['a', 'b', 'c']);
  });

  test('si el orden cambia mientras carga, empieza de nuevo', () async {
    var calls = 0;
    photos.onPhotos = (cursor) async {
      calls++;
      if (cursor == null) {
        return PhotoPage(items: [fakePhoto('a')], nextCursor: 'c1');
      }
      if (calls == 2) throw const ApiError(ApiErrorCode.photoOrderChanged);
      return PhotoPage(items: [fakePhoto('b')], nextCursor: null);
    };

    expect((await loaded(buildContainer())).ids, ['a', 'b']);
    expect(calls, 4);
  });

  test('un error al cargar queda en el estado para "Reintentar"', () async {
    photos.onPhotos = (_) async => throw const ApiError(ApiErrorCode.network);
    final container = buildContainer();

    await expectLater(loaded(container), throwsA(isA<ApiError>()));
  });

  group('mover', () {
    test('move lleva la foto a su lugar nuevo y marca cambios', () async {
      final container = buildContainer();
      await loaded(container);

      vm(container).move(0, 2);

      expect(stateOf(container).ids, ['b', 'c', 'a']);
      expect(stateOf(container).isDirty, isTrue);
    });

    test('volver al orden de antes no cuenta como cambio', () async {
      final container = buildContainer();
      await loaded(container);

      vm(container)
        ..moveAfter(0)
        ..moveBefore(1);

      expect(stateOf(container).ids, ['a', 'b', 'c']);
      expect(stateOf(container).isDirty, isFalse);
    });

    test('en los bordes y fuera de rango no hace nada', () async {
      final container = buildContainer();
      await loaded(container);

      vm(container)
        ..moveBefore(0)
        ..moveAfter(2)
        ..move(5, 0)
        ..move(-1, 1);

      expect(stateOf(container).ids, ['a', 'b', 'c']);
    });
  });

  group('elegir y mover sin arrastrar (WCAG 2.5.7)', () {
    test(
      'select elige la foto y moveSelected la mueve y dice dónde quedó',
      () async {
        final container = buildContainer();
        await loaded(container);

        vm(container).select('a');
        expect(stateOf(container).selectedIndex, 0);
        expect(vm(container).moveSelected(1), 1);
        expect(vm(container).moveSelected(1), 2);

        expect(stateOf(container).ids, ['b', 'c', 'a']);
        expect(stateOf(container).selectedId, 'a');
      },
    );

    test('en el borde o sin foto elegida no se mueve', () async {
      final container = buildContainer();
      await loaded(container);

      expect(vm(container).moveSelected(1), isNull);
      vm(container).select('a');
      expect(vm(container).moveSelected(-1), isNull);
      expect(stateOf(container).ids, ['a', 'b', 'c']);
    });

    test('tocar la misma foto la suelta', () async {
      final container = buildContainer();
      await loaded(container);

      vm(container)
        ..select('a')
        ..select('a');

      expect(stateOf(container).selectedId, isNull);
    });
  });

  group('guardar', () {
    test('sin cambios no llama a la API', () async {
      final container = buildContainer();
      await loaded(container);

      await vm(container).save();

      expect(photos.arrangements, isEmpty);
    });

    test(
      'manda todas las fotos, avisa y recarga el álbum y la cuadrícula',
      () async {
        final container = buildContainer()
          ..listen(albumProvider(albumId), (_, _) {})
          ..listen(albumPhotosProvider(albumId), (_, _) {});
        await loaded(container);
        await container.read(albumPhotosProvider(albumId).future);
        final photoCalls = photos.photoCalls.length;
        vm(container).move(2, 0);

        await vm(container).save();

        expect(photos.arrangements.single.$1, albumId);
        expect(photos.arrangements.single.$2, ['c', 'a', 'b']);
        expect(stateOf(container).outcome, ArrangeOutcome.saved);
        expect(notice(container), photoOrderSavedNotice);
        await container.read(albumProvider(albumId).future);
        await container.read(albumPhotosProvider(albumId).future);
        expect(albums.albumCalls, hasLength(2));
        expect(photos.photoCalls.length, greaterThan(photoCalls));
      },
    );

    test('mientras guarda, no se mueve ni se guarda otra vez', () async {
      final container = buildContainer();
      await loaded(container);
      final slow = Completer<void>();
      photos.onArrange = (_) => slow.future;
      vm(container).move(0, 1);

      final first = vm(container).save();
      expect(stateOf(container).isSaving, isTrue);
      vm(container).move(0, 2);
      await vm(container).save();
      slow.complete();
      await first;

      expect(photos.arrangements, hasLength(1));
      expect(photos.arrangements.single.$2, ['b', 'a', 'c']);
    });

    test('409 photo_order_outdated: vuelve a cargar y lo dice', () async {
      final container = buildContainer();
      await loaded(container);
      photos.onArrange = (_) async =>
          throw const ApiError(ApiErrorCode.photoOrderOutdated);
      vm(container).move(0, 1);

      await vm(container).save();
      final state = await loaded(container);

      expect(state.ids, ['a', 'b', 'c']);
      expect(state.isDirty, isFalse);
      expect(state.errorMessage, photosChangedWhileArranging);
      expect(state.outcome, isNull);
    });

    test(
      '409 y la recarga falla: ya no está "guardando" y el aviso sale después',
      () async {
        final container = buildContainer();
        await loaded(container);
        photos
          ..onArrange = ((_) async =>
              throw const ApiError(ApiErrorCode.photoOrderOutdated))
          ..onPhotos = ((_) async =>
              throw const ApiError(ApiErrorCode.network));
        vm(container).move(0, 1);

        await vm(container).save();
        await expectLater(loaded(container), throwsA(isA<ApiError>()));

        final async = container.read(arrangePhotosProvider(albumId));
        expect(async.hasError, isTrue);
        expect(async.value?.isSaving, isFalse);

        photos.onPhotos = (_) async =>
            PhotoPage(items: [fakePhoto('a')], nextCursor: null);
        container.invalidate(arrangePhotosProvider(albumId));
        expect(
          (await loaded(container)).errorMessage,
          photosChangedWhileArranging,
        );
      },
    );

    test('403: el dueño cambió el orden; vuelve al álbum con aviso', () async {
      final container = buildContainer();
      await loaded(container);
      photos.onArrange = (_) async =>
          throw const ApiError(ApiErrorCode.albumPermissionDenied);
      vm(container).move(0, 1);

      await vm(container).save();

      expect(stateOf(container).outcome, ArrangeOutcome.orderChanged);
      expect(notice(container), ownerChangedOrderNotice);
    });

    test('404: el álbum ya no está', () async {
      final container = buildContainer();
      await loaded(container);
      photos.onArrange = (_) async =>
          throw const ApiError(ApiErrorCode.notFound);
      vm(container).move(0, 1);

      await vm(container).save();

      expect(stateOf(container).outcome, ArrangeOutcome.gone);
    });

    test(
      'sin conexión: queda en la pantalla con el mensaje y los cambios',
      () async {
        final container = buildContainer();
        await loaded(container);
        photos.onArrange = (_) async =>
            throw const ApiError(ApiErrorCode.network);
        vm(container).move(0, 1);

        await vm(container).save();

        final state = stateOf(container);
        expect(
          state.errorMessage,
          'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.',
        );
        expect(state.isSaving, isFalse);
        expect(state.ids, ['b', 'a', 'c']);
        expect(state.outcome, isNull);
      },
    );
  });
}
