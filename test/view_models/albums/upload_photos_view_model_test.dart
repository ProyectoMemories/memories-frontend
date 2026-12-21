import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photo_picker.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/albums/upload_photos_view_model.dart';
import 'package:memories/view_models/auth/register_view_model.dart'
    show todayProvider;
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';

const albumId = 'a1';

void main() {
  late FakeAlbumsRepository albums;
  late FakePhotosRepository photos;
  late FakePhotoPicker picker;

  Future<ProviderContainer> buildContainer({AlbumDates? dates}) async {
    albums.onAlbum = (id) async => fakeAlbum('Viaje', id: id, dates: dates);
    final container = ProviderContainer.test(
      overrides: [
        albumsRepositoryProvider.overrideWithValue(albums),
        photosRepositoryProvider.overrideWithValue(photos),
        photoPickerProvider.overrideWithValue(picker),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
        todayProvider.overrideWithValue(() => DateTime(2026, 12, 15)),
      ],
    );
    // Como en la app: el álbum y sus fotos están abiertos debajo.
    container
      ..listen(albumProvider(albumId), (_, _) {})
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(uploadPhotosProvider(albumId), (_, _) {});
    await container.read(albumProvider(albumId).future);
    await container.read(albumPhotosProvider(albumId).future);
    return container;
  }

  UploadPhotosViewModel vm(ProviderContainer container) =>
      container.read(uploadPhotosProvider(albumId).notifier);

  UploadPhotosState stateOf(ProviderContainer container) =>
      container.read(uploadPhotosProvider(albumId));

  List<PhotoDate> dates(ProviderContainer container) => [
    for (final item in stateOf(container).items) item.date,
  ];

  setUp(() {
    albums = FakeAlbumsRepository();
    photos = FakePhotosRepository()
      ..onPhotos = (_) async => const PhotoPage(items: [], nextCursor: null);
    picker = FakePhotoPicker()
      ..many = [fakePicked('a.jpg'), fakePicked('b.jpg'), fakePicked('c.jpg')];
  });

  group('fecha inicial (P3)', () {
    test('el mes de inicio del álbum, sin día', () async {
      final container = await buildContainer(
        dates: AlbumDates(DateTime(2024, 7, 20)),
      );

      await vm(container).pick();

      expect(dates(container), List.filled(3, const PhotoDate(2024, 7)));
    });

    test('sin fecha del álbum, el mes actual', () async {
      final container = await buildContainer();

      await vm(container).pick();

      expect(dates(container).first, const PhotoDate(2026, 12));
    });

    test('si el álbum empieza en el futuro, el mes actual', () async {
      final container = await buildContainer(
        dates: AlbumDates(DateTime(2027, 2)),
      );

      await vm(container).pick();

      expect(dates(container).first, const PhotoDate(2026, 12));
    });
  });

  group('elegir', () {
    test('cancelar no agrega nada', () async {
      picker.many = [];
      final container = await buildContainer();

      await vm(container).pick();

      expect(stateOf(container).items, isEmpty);
    });

    test('pide solo las que faltan para 20 y se queda las primeras', () async {
      picker.many = [for (var i = 0; i < 18; i++) fakePicked('$i.jpg')];
      final container = await buildContainer();
      await vm(container).pick();

      picker.many = [for (var i = 0; i < 5; i++) fakePicked('x$i.jpg')];
      await vm(container).pick();

      expect(picker.limits, [20, 2]);
      expect(stateOf(container).items, hasLength(20));
      expect(stateOf(container).items.last.photo.name, 'x1.jpg');
      expect(stateOf(container).tooManyPicked, isTrue);
    });

    test(
      'lo que no es JPEG, PNG ni WebP no se agrega y dice por qué',
      () async {
        picker
          ..many = [fakePicked('a.jpg')]
          ..rejected = ['logo.svg'];
        final container = await buildContainer();

        await vm(container).pick();

        expect(stateOf(container).items.map((i) => i.photo.name), ['a.jpg']);
        expect(stateOf(container).rejected, ['logo.svg']);
        expect(
          rejectedPhotosNotice(stateOf(container).rejected),
          '«logo.svg» no se agregó: solo se aceptan fotos JPEG, PNG o WebP.',
        );

        vm(container).select(0);
        expect(stateOf(container).rejected, isEmpty);
      },
    );

    test('si todo se rechaza, no toca "Usar esta fecha"', () async {
      picker
        ..many = []
        ..rejected = ['a.svg', 'b.svg', 'c.svg', 'd.svg', 'e.svg'];
      final container = await buildContainer();
      final before = stateOf(container).sameDate;

      await vm(container).pick();

      expect(stateOf(container).items, isEmpty);
      expect(stateOf(container).sameDate, before);
      expect(
        rejectedPhotosNotice(stateOf(container).rejected),
        '5 archivos no se agregaron (a.svg, b.svg, c.svg y 2 más): solo se '
        'aceptan fotos JPEG, PNG o WebP.',
      );
    });

    test('el selector avisa que se eligieron de más (web)', () async {
      picker
        ..many = [fakePicked('a.jpg')]
        ..tooMany = true;
      final container = await buildContainer();

      await vm(container).pick();

      expect(stateOf(container).items, hasLength(1));
      expect(stateOf(container).tooManyPicked, isTrue);
    });

    test('con 20 ya elegidas no abre la galería y avisa', () async {
      picker.many = [for (var i = 0; i < 20; i++) fakePicked('$i.jpg')];
      final container = await buildContainer();
      await vm(container).pick();

      await vm(container).pick();

      expect(picker.limits, [20]);
      expect(stateOf(container).tooManyPicked, isTrue);
    });

    test('quitar la última elegida mueve la selección', () async {
      final container = await buildContainer();
      await vm(container).pick();
      vm(container).select(2);

      vm(container).remove(2);

      expect(stateOf(container).items.map((i) => i.photo.name), [
        'a.jpg',
        'b.jpg',
      ]);
      expect(stateOf(container).selected, 1);
    });
  });

  group('fechas', () {
    test('con "Usar esta fecha", cambia la de todas', () async {
      final container = await buildContainer();
      await vm(container).pick();

      vm(container).setDate(const PhotoDate(2025, 1, 5));

      expect(dates(container), List.filled(3, const PhotoDate(2025, 1, 5)));
    });

    test('sin "Usar esta fecha", solo la elegida', () async {
      final container = await buildContainer();
      await vm(container).pick();
      vm(container)
        ..setSameDate(false)
        ..select(1)
        ..setDate(const PhotoDate(2025, 1));

      expect(dates(container), [
        const PhotoDate(2026, 12),
        const PhotoDate(2025, 1),
        const PhotoDate(2026, 12),
      ]);
    });

    test('volver a marcarla copia la fecha de la elegida', () async {
      final container = await buildContainer();
      await vm(container).pick();
      vm(container)
        ..setSameDate(false)
        ..select(1)
        ..setDate(const PhotoDate(2025, 1))
        ..setSameDate(true);

      expect(dates(container), List.filled(3, const PhotoDate(2025, 1)));
    });
  });

  group('fecha desde la foto (HU-25, P5)', () {
    const taken = PhotoDate(2019, 7, 28);

    test('la foto con fecha la usa; las demás, la inicial', () async {
      picker.many = [fakePicked('a.jpg', takenOn: taken), fakePicked('b.jpg')];
      final container = await buildContainer(
        dates: AlbumDates(DateTime(2024, 7, 20)),
      );

      await vm(container).pick();

      final [first, second] = stateOf(container).items;
      expect((first.date, first.fromPhoto), (taken, true));
      expect(
        (second.date, second.fromPhoto),
        (const PhotoDate(2024, 7), false),
      );
    });

    test(
      'si alguna trajo fecha, "Usar esta fecha" empieza desmarcada',
      () async {
        picker.many = [
          fakePicked('a.jpg'),
          fakePicked('b.jpg', takenOn: taken),
        ];
        final container = await buildContainer();

        await vm(container).pick();

        expect(stateOf(container).sameDate, isFalse);
        expect(stateOf(container).samePlace, isTrue);
      },
    );

    test('si ninguna trajo fecha, empieza marcada', () async {
      final container = await buildContainer();

      await vm(container).pick();

      expect(stateOf(container).sameDate, isTrue);
    });

    test('una fecha futura o de antes de 1900 no se usa', () async {
      picker.many = [
        fakePicked('a.jpg', takenOn: const PhotoDate(2026, 12, 16)),
        fakePicked('b.jpg', takenOn: const PhotoDate(1899, 12, 31)),
      ];
      final container = await buildContainer();

      await vm(container).pick();

      expect(dates(container), List.filled(2, const PhotoDate(2026, 12)));
      expect(stateOf(container).items.any((i) => i.fromPhoto), isFalse);
      expect(stateOf(container).sameDate, isTrue);
    });

    test('cambiar la fecha deja de ser "Desde la foto"', () async {
      picker.many = [fakePicked('a.jpg', takenOn: taken)];
      final container = await buildContainer();
      await vm(container).pick();

      vm(container).setDate(const PhotoDate(2020));

      expect(stateOf(container).items.single.fromPhoto, isFalse);
      expect(dates(container), [const PhotoDate(2020)]);
    });

    test('confirmar la misma fecha sigue siendo "Desde la foto"', () async {
      picker.many = [fakePicked('a.jpg', takenOn: taken)];
      final container = await buildContainer();
      await vm(container).pick();

      vm(container).setDate(taken);

      expect(stateOf(container).items.single.fromPhoto, isTrue);
    });

    test('poner un lugar no cambia "Desde la foto"', () async {
      picker.many = [fakePicked('a.jpg', takenOn: taken)];
      final container = await buildContainer();
      await vm(container).pick();

      vm(container).setLocation(fakeCusco);

      expect(stateOf(container).items.single.fromPhoto, isTrue);
    });

    test('cada casilla va por su lado', () async {
      final container = await buildContainer();
      await vm(container).pick();
      vm(container)
        ..setSameDate(false)
        ..setLocation(fakeCusco)
        ..setDate(const PhotoDate(2020));

      expect(dates(container), [
        const PhotoDate(2020),
        const PhotoDate(2026, 12),
        const PhotoDate(2026, 12),
      ]);
      expect(stateOf(container).items.map((i) => i.location), [
        fakeCusco,
        fakeCusco,
        fakeCusco,
      ]);
    });

    test(
      'marcar "Usar esta fecha" copia la de la que se ve a las demás',
      () async {
        picker.many = [
          fakePicked('a.jpg', takenOn: taken),
          fakePicked('b.jpg'),
        ];
        final container = await buildContainer();
        await vm(container).pick();

        vm(container).setSameDate(true);

        final [first, second] = stateOf(container).items;
        expect((first.date, first.fromPhoto), (taken, true));
        expect((second.date, second.fromPhoto), (taken, false));
      },
    );

    test('al sumar con "+", sin fecha toman la de la que se ve', () async {
      final container = await buildContainer();
      await vm(container).pick();
      vm(container).setDate(const PhotoDate(2020, 5));
      picker.many = [fakePicked('d.jpg')];

      await vm(container).pick();

      expect(dates(container).last, const PhotoDate(2020, 5));
      expect(stateOf(container).sameDate, isTrue);
    });

    test(
      'al sumar con "+" una con fecha, la usa y desmarca la casilla',
      () async {
        final container = await buildContainer();
        await vm(container).pick();
        picker.many = [fakePicked('d.jpg', takenOn: taken)];

        await vm(container).pick();

        expect(dates(container).last, taken);
        expect(stateOf(container).sameDate, isFalse);
      },
    );
  });

  group('lugar (HU-21)', () {
    const otro = PhotoLocation('Plaza de Armas, Cusco', -13.5, -71.9);

    List<PhotoLocation?> locations(ProviderContainer container) => [
      for (final item in stateOf(container).items) item.location,
    ];

    test('empieza sin lugar', () async {
      final container = await buildContainer();
      await vm(container).pick();

      expect(locations(container), List.filled(3, null));
    });

    test('con la casilla, el lugar va a todas; quitarlo, de todas', () async {
      final container = await buildContainer();
      await vm(container).pick();

      vm(container).setLocation(fakeCusco);
      expect(locations(container), List.filled(3, fakeCusco));

      vm(container).setLocation(null);
      expect(locations(container), List.filled(3, null));
    });

    test(
      'sin la casilla, solo la elegida; volver a marcarla lo copia',
      () async {
        final container = await buildContainer();
        await vm(container).pick();
        vm(container)
          ..setLocation(fakeCusco)
          ..setSamePlace(false)
          ..select(2)
          ..setLocation(otro);
        expect(locations(container), [fakeCusco, fakeCusco, otro]);

        vm(container).setSamePlace(true);
        expect(locations(container), List.filled(3, otro));
      },
    );

    test('las que se suman toman el lugar de la que se ve', () async {
      final container = await buildContainer();
      await vm(container).pick();
      vm(container).setLocation(fakeCusco);
      picker.many = [fakePicked('d.jpg')];

      await vm(container).pick();

      expect(locations(container).last, fakeCusco);
    });

    test('sube cada foto con su lugar', () async {
      final container = await buildContainer();
      await vm(container).pick();
      vm(container).setLocation(fakeCusco);

      await vm(container).upload();

      expect(photos.uploads.map((u) => u.$4), List.filled(3, fakeCusco));
      final grid = container.read(albumPhotosProvider(albumId)).value!;
      expect(grid.items.first.location, fakeCusco);
    });

    test('cambiar el lugar quita el error de lugar y deja la fecha', () async {
      photos.onUpload = (_, _) async =>
          throw const ApiError(ApiErrorCode.invalidLocation);
      picker.many = [fakePicked('a.jpg')];
      final container = await buildContainer();
      await vm(container).pick();
      vm(container).setLocation(fakeCusco);
      await vm(container).upload();

      vm(container).setLocation(otro);

      final item = stateOf(container).items.single;
      expect(item.problem, isNull);
      expect(item.location, otro);
      expect(item.date, const PhotoDate(2026, 12));
    });
  });

  group('subir', () {
    test('de a una, con su fecha; al terminar avisa en el álbum', () async {
      final container = await buildContainer();
      await vm(container).pick();

      final result = await vm(container).upload();

      expect(result.outcome, UploadOutcome.allUploaded);
      expect(photos.uploads.map((u) => (u.$1, u.$2.name, u.$3)), [
        (albumId, 'a.jpg', const PhotoDate(2026, 12)),
        (albumId, 'b.jpg', const PhotoDate(2026, 12)),
        (albumId, 'c.jpg', const PhotoDate(2026, 12)),
      ]);
      final grid = container.read(albumPhotosProvider(albumId)).value!;
      expect(grid.items, hasLength(3));
      expect(
        container
            .read(albumNoticeProvider.notifier)
            .take(AlbumNoticePlace.album),
        '3 fotos subidas al álbum',
      );
    });

    test('una sola dice "1 foto subida al álbum"', () async {
      picker.many = [fakePicked('a.jpg')];
      final container = await buildContainer();
      await vm(container).pick();

      await vm(container).upload();

      expect(
        container
            .read(albumNoticeProvider.notifier)
            .take(AlbumNoticePlace.album),
        '1 foto subida al álbum',
      );
    });

    test('muestra el progreso mientras sube', () async {
      final gate = Completer<void>();
      photos.onUpload = (photo, date) async {
        await gate.future;
        return fakePhoto(photo.name, takenOn: date);
      };
      final container = await buildContainer();
      await vm(container).pick();

      final uploading = vm(container).upload();
      await Future<void>.delayed(Duration.zero);

      expect(stateOf(container).uploading, (current: 1, total: 3));
      gate.complete();
      await uploading;
    });

    for (final (code, problem) in [
      (ApiErrorCode.photoTooLarge, UploadProblem.tooLarge),
      (ApiErrorCode.unsupportedPhotoType, UploadProblem.unsupportedType),
      (ApiErrorCode.invalidPhotoDate, UploadProblem.invalidDate),
      (ApiErrorCode.invalidLocation, UploadProblem.invalidLocation),
      (ApiErrorCode.network, UploadProblem.failed),
    ]) {
      test('si una falla por ${code.name}, se queda solo con esa', () async {
        photos.onUpload = (photo, date) async => photo.name == 'b.jpg'
            ? throw ApiError(code)
            : fakePhoto(photo.name, takenOn: date);
        final container = await buildContainer();
        await vm(container).pick();

        final result = await vm(container).upload();

        expect(result, (
          outcome: UploadOutcome.someFailed,
          notice: 'Se subieron 2 de 3 fotos.',
        ));
        final state = stateOf(container);
        expect(state.items.single.photo.name, 'b.jpg');
        expect(state.items.single.problem, problem);
        expect(state.isRetry, isTrue);
        expect(state.isUploading, isFalse);
      });
    }

    test('reintentar sube solo las que fallaron', () async {
      var fail = true;
      photos.onUpload = (photo, date) async => fail && photo.name == 'b.jpg'
          ? throw const ApiError(ApiErrorCode.network)
          : fakePhoto(photo.name, takenOn: date);
      final container = await buildContainer();
      await vm(container).pick();
      await vm(container).upload();
      fail = false;

      final result = await vm(container).upload();

      expect(result.outcome, UploadOutcome.allUploaded);
      expect(photos.uploads.map((u) => u.$2.name), [
        'a.jpg',
        'b.jpg',
        'c.jpg',
        'b.jpg',
      ]);
      expect(
        container
            .read(albumNoticeProvider.notifier)
            .take(AlbumNoticePlace.album),
        '1 foto subida al álbum',
      );
    });

    test('cambiar la fecha quita el error de fecha, no los otros', () async {
      photos.onUpload = (photo, _) async => throw ApiError(
        photo.name == 'a.jpg'
            ? ApiErrorCode.invalidPhotoDate
            : ApiErrorCode.photoTooLarge,
      );
      picker.many = [fakePicked('a.jpg'), fakePicked('b.jpg')];
      final container = await buildContainer();
      await vm(container).pick();
      await vm(container).upload();

      vm(container).setDate(const PhotoDate(2025, 1));

      expect(stateOf(container).items.map((i) => i.problem), [
        null,
        UploadProblem.tooLarge,
      ]);
    });

    test('un 403 se detiene, recarga el álbum y lo avisa', () async {
      photos.onUpload = (photo, date) async => photo.name == 'b.jpg'
          ? throw const ApiError(ApiErrorCode.albumPermissionDenied)
          : fakePhoto(photo.name, takenOn: date);
      final container = await buildContainer();
      await vm(container).pick();
      final albumCalls = albums.albumCalls.length;

      final result = await vm(container).upload();
      await container.read(albumProvider(albumId).future);

      expect(result.outcome, UploadOutcome.stopped);
      expect(photos.uploads, hasLength(2));
      expect(albums.albumCalls.length, albumCalls + 1);
      expect(
        container
            .read(albumNoticeProvider.notifier)
            .take(AlbumNoticePlace.album),
        'Solo el dueño y los editores pueden subir fotos.',
      );
      // La que sí subió ya está en la cuadrícula.
      expect(
        container.read(albumPhotosProvider(albumId)).value!.items,
        hasLength(1),
      );
    });

    test('un 404 se detiene y recarga el álbum, sin aviso', () async {
      photos.onUpload = (_, _) async =>
          throw const ApiError(ApiErrorCode.notFound);
      final container = await buildContainer();
      await vm(container).pick();

      final result = await vm(container).upload();

      expect(result.outcome, UploadOutcome.stopped);
      expect(photos.uploads, hasLength(1));
      expect(container.read(albumNoticeProvider), isNull);
    });

    test('mientras sube, un segundo toque no hace nada', () async {
      final gate = Completer<void>();
      photos.onUpload = (photo, date) async {
        await gate.future;
        return fakePhoto(photo.name, takenOn: date);
      };
      final container = await buildContainer();
      await vm(container).pick();

      final first = vm(container).upload();
      final second = await vm(container).upload();
      gate.complete();
      await first;

      expect(second.outcome, UploadOutcome.ignored);
      expect(photos.uploads, hasLength(3));
    });
  });
}
