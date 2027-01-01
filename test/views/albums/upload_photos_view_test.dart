import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/views/albums/photo_date_sheet.dart';
import 'package:memories/views/albums/photo_grid.dart';
import 'package:memories/views/albums/photo_place_card.dart';
import 'package:memories/views/albums/upload_photos_view.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../../view_models/albums/places_fakes.dart' show machuPicchu;
import '../signed_in_app.dart';
import '../widgets/birth_date_wheels.dart' show spinWheel;
import 'album_test_helpers.dart' show tapVisible;

/// Un álbum todavía sin fotos.
FakePhotosRepository emptyAlbum() =>
    FakePhotosRepository()
      ..onPhotos = (_) async => const PhotoPage(items: [], nextCursor: null);

void main() {
  /// El álbum (que empieza en julio de 2024) abierto, con las fotos de la
  /// galería falsa listas para elegir.
  Future<SignedInApp> openAlbum(
    WidgetTester tester, {
    List<PickedPhoto>? picked,
    FakePhotosRepository? photos,
  }) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async =>
          fakeAlbum('Viaje', id: id, dates: AlbumDates(DateTime(2024, 7, 20)));
    final picker = FakePhotoPicker()
      ..many =
          picked ??
          [fakePicked('a.jpg'), fakePicked('b.jpg'), fakePicked('c.jpg')];
    final app = await SignedInApp.pump(
      tester,
      albums: albums,
      photos: photos ?? emptyAlbum(),
      picker: picker,
    );
    app.container.read(routerProvider).go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> tapUpload(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(OutlinedButton, 'Subir fotos'));
    await tester.pumpAndSettle();
  }

  testWidgets('abre la galería; con lo elegido muestra la tira y la fecha', (
    tester,
  ) async {
    final app = await openAlbum(tester);

    await tapUpload(tester);

    expect(app.location, AppRoutes.uploadPhotos('a1'));
    expect(app.picker.limits, [20]);
    expect(find.bySemanticsLabel('Foto 1 de 3, elegida'), findsOneWidget);
    expect(find.text('FOTO 1 DE 3'), findsOneWidget);
    // P3: el mes de inicio del álbum, sin día.
    expect(find.text('julio de 2024'), findsOneWidget);
    expect(find.text(dateHint), findsOneWidget);
    expect(find.text(fromPhotoHint), findsNothing);
    expect(find.text('Usar esta fecha en las 3 fotos'), findsOneWidget);
    expect(find.text('Usar este lugar en las 3 fotos'), findsOneWidget);
    expect(find.text('Subir 3 fotos'), findsOneWidget);
  });

  testWidgets('si cancela la galería, vuelve al álbum', (tester) async {
    final app = await openAlbum(tester, picked: []);

    await tapUpload(tester);

    expect(app.location, AppRoutes.album('a1'));
  });

  testWidgets('con una sola foto no hay casilla y dice "Subir 1 foto"', (
    tester,
  ) async {
    await openAlbum(tester, picked: [fakePicked('a.jpg')]);

    await tapUpload(tester);

    expect(find.textContaining('Usar est'), findsNothing);
    expect(find.text('Subir 1 foto'), findsOneWidget);
  });

  testWidgets('sube todas, vuelve al álbum con el aviso y las ve', (
    tester,
  ) async {
    final app = await openAlbum(tester);
    await tapUpload(tester);

    await tester.tap(find.text('Subir 3 fotos'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.album('a1'));
    expect(find.text('3 fotos subidas al álbum'), findsOneWidget);
    expect(find.byType(PhotoThumbnail), findsNWidgets(3));
    expect(app.photos.uploads.map((u) => u.$3), [
      for (var i = 0; i < 3; i++) const PhotoDate(2024, 7),
    ]);
  });

  testWidgets('mientras sube, el botón cuenta y salir pide confirmar', (
    tester,
  ) async {
    final gate = Completer<void>();
    final photos = emptyAlbum();
    photos.onUpload = (photo, date) async {
      await gate.future;
      return fakePhoto(photo.name, takenOn: date);
    };
    final app = await openAlbum(tester, photos: photos);
    await tapUpload(tester);

    await tester.tap(find.text('Subir 3 fotos'));
    await tester.pump();
    expect(find.text('Subiendo 1 de 3…'), findsOneWidget);
    // El lector de pantalla anuncia el avance.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Subiendo 1 de 3…').first),
      isSemantics(isLiveRegion: true),
    );

    // El indicador gira mientras sube: no se asienta nunca.
    Future<void> frames() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.tap(find.byTooltip('Cerrar'));
    await frames();
    expect(find.text('¿Dejar de subir?'), findsOneWidget);
    await tester.tap(find.text('Seguir subiendo'));
    await frames();
    expect(app.location, AppRoutes.uploadPhotos('a1'));

    gate.complete();
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.album('a1'));
  });

  testWidgets('"Dejar de subir" sale; las que subieron se quedan', (
    tester,
  ) async {
    final second = Completer<void>();
    final photos = emptyAlbum();
    photos.onUpload = (photo, date) async {
      if (photo.name != 'a.jpg') await second.future;
      return fakePhoto(photo.name, takenOn: date);
    };
    final app = await openAlbum(tester, photos: photos);
    await tapUpload(tester);
    await tester.tap(find.text('Subir 3 fotos'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    await tester.tap(find.byTooltip('Cerrar'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Dejar de subir'));
    await tester.pumpAndSettle();
    second.complete();
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.album('a1'));
    // La segunda terminó después de salir y también se ve; la tercera no
    // se pidió.
    expect(app.photos.uploads, hasLength(2));
    expect(find.byType(PhotoThumbnail), findsNWidgets(2));
  });

  testWidgets('si una falla, se queda con ella, su motivo y "Reintentar"', (
    tester,
  ) async {
    final photos = emptyAlbum();
    photos.onUpload = (photo, date) async => photo.name == 'b.jpg'
        ? throw const ApiError(ApiErrorCode.photoTooLarge)
        : fakePhoto(photo.name, takenOn: date);
    final app = await openAlbum(tester, photos: photos);
    await tapUpload(tester);

    await tester.tap(find.text('Subir 3 fotos'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.uploadPhotos('a1'));
    expect(find.text('Se subieron 2 de 3 fotos.'), findsOneWidget);
    expect(find.text('Pesa más de 5 MB.'), findsOneWidget);
    expect(find.text('FOTO 1 DE 1'), findsOneWidget);
    expect(find.text('Reintentar 1 foto'), findsOneWidget);
  });

  testWidgets('la fecha se elige con las ruedas, también "Sin día"', (
    tester,
  ) async {
    final app = await openAlbum(tester);
    await tapUpload(tester);

    await tester.tap(find.text('julio de 2024'));
    await tester.pumpAndSettle();
    expect(find.text('Fecha de la foto'), findsOneWidget);
    await spinWheel(tester, PhotoDateSheet.dayKey, 12);
    await tester.tap(find.text('Usar esta fecha'));
    await tester.pumpAndSettle();

    expect(find.text('12 de julio de 2024'), findsOneWidget);
    await tester.tap(find.text('Subir 3 fotos'));
    await tester.pumpAndSettle();
    expect(app.photos.uploads.first.$3, const PhotoDate(2024, 7, 12));
  });

  testWidgets('sin "Usar esta fecha", cada foto tiene la suya', (tester) async {
    final app = await openAlbum(tester);
    await tapUpload(tester);

    await tester.tap(find.text('Usar esta fecha en las 3 fotos'));
    await tester.tap(find.bySemanticsLabel('Foto 2 de 3'));
    await tester.pumpAndSettle();
    expect(find.text('FOTO 2 DE 3'), findsOneWidget);
    await tester.tap(find.text('julio de 2024'));
    await tester.pumpAndSettle();
    // 0 es "Sin mes": marzo es el 3.
    await spinWheel(tester, PhotoDateSheet.monthKey, 3);
    await tester.tap(find.text('Usar esta fecha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Subir 3 fotos'));
    await tester.pumpAndSettle();

    expect(app.photos.uploads.map((u) => u.$3), [
      const PhotoDate(2024, 7),
      const PhotoDate(2024, 3),
      const PhotoDate(2024, 7),
    ]);
  });

  testWidgets('la foto con fecha dice "Desde la foto" y la casilla empieza '
      'desmarcada', (tester) async {
    final app = await openAlbum(
      tester,
      picked: [
        fakePicked('a.jpg', takenOn: const PhotoDate(2019, 7, 28)),
        fakePicked('b.jpg'),
      ],
    );
    await tapUpload(tester);

    expect(find.text('28 de julio de 2019'), findsOneWidget);
    expect(find.text(fromPhotoHint), findsOneWidget);
    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
    // Se lee junto con la fecha: "Fecha de la foto, 28 de julio de 2019,
    // Desde la foto".
    expect(find.bySemanticsLabel('Fecha de la foto'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Fecha de la foto')),
      isSemantics(value: '28 de julio de 2019', hint: fromPhotoHint),
    );
    expect(
      tester.getSemantics(
        find.ancestor(
          of: find.text('Usar esta fecha en las 2 fotos'),
          matching: find.byType(InkWell),
        ),
      ),
      isSemantics(hasCheckedState: true, isChecked: false),
    );

    await tester.tap(find.bySemanticsLabel('Foto 2 de 2'));
    await tester.pumpAndSettle();
    expect(find.text('julio de 2024'), findsOneWidget);
    expect(find.text(dateHint), findsOneWidget);

    await tester.tap(find.text('Subir 2 fotos'));
    await tester.pumpAndSettle();
    expect(app.photos.uploads.map((u) => u.$3), [
      const PhotoDate(2019, 7, 28),
      const PhotoDate(2024, 7),
    ]);
  });

  testWidgets('quitar una foto de la tira', (tester) async {
    await openAlbum(tester);
    await tapUpload(tester);

    await tester.tap(find.bySemanticsLabel('Quitar esta foto'));
    await tester.pumpAndSettle();

    expect(find.text('FOTO 1 DE 2'), findsOneWidget);
    expect(find.text('Subir 2 fotos'), findsOneWidget);
  });

  testWidgets('al quitar todas, ofrece elegir otras', (tester) async {
    final app = await openAlbum(tester, picked: [fakePicked('a.jpg')]);
    await tapUpload(tester);

    await tester.tap(find.bySemanticsLabel('Quitar esta foto'));
    await tester.pumpAndSettle();

    expect(find.text(noPhotosPickedText), findsOneWidget);
    expect(find.textContaining('Subir 1'), findsNothing);

    app.picker.many = [fakePicked('b.jpg'), fakePicked('c.jpg')];
    await tester.tap(find.widgetWithText(FilledButton, 'Elegir fotos'));
    await tester.pumpAndSettle();

    expect(find.text('FOTO 1 DE 2'), findsOneWidget);
  });

  testWidgets('la hoja no deja elegir meses futuros', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PhotoDateSheet(
            initial: const PhotoDate(2026, 12),
            today: DateTime(2026, 12, 15),
          ),
        ),
      ),
    );

    final months = tester.widget<ListWheelScrollView>(
      find.descendant(
        of: find.byKey(PhotoDateSheet.monthKey),
        matching: find.byType(ListWheelScrollView),
      ),
    );
    final days = tester.widget<ListWheelScrollView>(
      find.descendant(
        of: find.byKey(PhotoDateSheet.dayKey),
        matching: find.byType(ListWheelScrollView),
      ),
    );
    // "Sin mes" y de enero a diciembre.
    expect(
      (months.childDelegate as ListWheelChildBuilderDelegate).childCount,
      13,
    );
    // "Sin día" y del 1 al 15.
    expect(
      (days.childDelegate as ListWheelChildBuilderDelegate).childCount,
      16,
    );
  });

  group('lugar (HU-21)', () {
    Future<void> choosePlace(WidgetTester tester) async {
      await tapVisible(tester, find.text('Agregar lugar'));
      await tester.enterText(find.byType(TextField), 'machu');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text(machuPicchu.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usar este lugar'));
      await tester.pumpAndSettle();
    }

    testWidgets('elegir un lugar muestra la tarjeta y sube con él', (
      tester,
    ) async {
      final app = await openAlbum(tester);
      await tapUpload(tester);
      expect(find.text('LUGAR · OPCIONAL'), findsOneWidget);

      await choosePlace(tester);

      expect(find.byType(PhotoPlaceCard), findsOneWidget);
      expect(find.text('Machu Picchu, Cusco'), findsOneWidget);
      await tester.tap(find.text('Subir 3 fotos'));
      await tester.pumpAndSettle();
      expect(
        app.photos.uploads.map((upload) => upload.$4?.name),
        List.filled(3, 'Machu Picchu, Cusco'),
      );
    });

    testWidgets('"Quitar lugar" vuelve a "Agregar lugar"', (tester) async {
      await openAlbum(tester);
      await tapUpload(tester);
      await choosePlace(tester);

      await tapVisible(tester, find.byTooltip('Quitar lugar'));

      expect(find.byType(PhotoPlaceCard), findsNothing);
      expect(find.text('Agregar lugar'), findsOneWidget);
    });

    testWidgets('un lugar rechazado se ve bajo el lugar, no bajo la fecha', (
      tester,
    ) async {
      final photos = emptyAlbum()
        ..onUpload = (_, _) async =>
            throw const ApiError(ApiErrorCode.invalidLocation);
      await openAlbum(tester, picked: [fakePicked('a.jpg')], photos: photos);
      await tapUpload(tester);
      await choosePlace(tester);

      await tester.tap(find.text('Subir 1 foto'));
      await tester.pumpAndSettle();

      expect(find.text('Elige otro lugar para esta foto.'), findsOneWidget);
      expect(find.text(dateHint), findsOneWidget);
    });
  });
}
