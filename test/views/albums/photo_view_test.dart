import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/views/albums/edit_photo_sheet.dart';
import 'package:memories/views/albums/photo_grid.dart';
import 'package:memories/views/albums/photo_place_card.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../signed_in_app.dart';
import 'album_test_helpers.dart' show tapVisible;

void main() {
  /// Mi usuario en los tests (el perfil falso de Ana).
  const me = 'ana.paz';

  /// Tres fotos: una mía con día, una de otra persona sin día y una de una
  /// cuenta eliminada.
  FakePhotosRepository threePhotos() =>
      FakePhotosRepository()
        ..onPhotos = (_) async => PhotoPage(
          items: [
            fakePhoto('f3', by: me),
            fakePhoto('f2', by: 'luis.rios', takenOn: const PhotoDate(2026, 2)),
            fakePhoto('f1', by: null, takenOn: const PhotoDate(2025, 12, 31)),
          ],
          nextCursor: null,
        );

  Future<SignedInApp> openPhoto(
    WidgetTester tester, {
    AlbumRole role = AlbumRole.owner,
    AlbumCover? cover,
    FakePhotosRepository? photos,
    String photoId = 'f3',
    Size? screen,
  }) async {
    if (screen != null) {
      tester.view
        ..physicalSize = screen
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => Album(
        id: id,
        name: 'Viaje',
        category: const AlbumCategory.base(AlbumBaseCategory.travel),
        description: null,
        dates: null,
        role: role,
        cover: cover,
      );
    final app = await SignedInApp.pump(
      tester,
      albums: albums,
      photos: photos ?? threePhotos(),
    );
    final router = app.container.read(routerProvider);
    router.go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    router.push(AppRoutes.albumPhoto('a1', photoId));
    await tester.pumpAndSettle();
    return app;
  }

  Finder button(String label) => find.widgetWithText(OutlinedButton, label);

  testWidgets('tocar una miniatura abre "Foto"', (tester) async {
    final app = await SignedInApp.pump(tester, photos: threePhotos());
    app.container.read(routerProvider).go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PhotoThumbnail).at(1));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.albumPhoto('a1', 'f2'));
    expect(find.text('FEBRERO DE 2026'), findsOneWidget);
  });

  testWidgets('dueño: fecha, "Subida por ti", portada y borrar', (
    tester,
  ) async {
    await openPhoto(tester);

    expect(find.text('12 DE MARZO DE 2026'), findsOneWidget);
    expect(find.text('Subida por ti'), findsOneWidget);
    expect(button('Usar como portada'), findsOneWidget);
    expect(button('Borrar'), findsOneWidget);
    // §17.5: "Descargar" solo arriba; P3: "Editar" y "Borrar" en una fila,
    // "Usar como portada" debajo.
    expect(button('Editar'), findsOneWidget);
    expect(
      tester.getTopLeft(button('Editar')).dy,
      greaterThan(tester.getTopLeft(button('Descargar')).dy),
    );
    expect(
      tester.getSize(button('Descargar')).width,
      greaterThan(tester.getSize(button('Editar')).width),
    );
    expect(
      tester.getTopLeft(button('Editar')).dy,
      tester.getTopLeft(button('Borrar')).dy,
    );
    expect(
      tester.getTopLeft(button('Usar como portada')).dy,
      greaterThan(tester.getTopLeft(button('Borrar')).dy),
    );
  });

  testWidgets('"Volver" va arriba, fuera de la foto, con el nombre del álbum', (
    tester,
  ) async {
    await openPhoto(tester, screen: const Size(1280, 900));

    expect(find.byTooltip('Volver'), findsOneWidget);
    expect(find.text('Viaje'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.byTooltip('Volver')).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(PageView)).dy),
    );
    // En PC, "Foto anterior" es otro botón, dentro de la foto.
    await tester.tap(find.byTooltip('Foto siguiente'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byTooltip('Foto anterior')).dy,
      greaterThan(tester.getBottomLeft(find.byTooltip('Volver')).dy),
    );
  });

  testWidgets('"Volver" queda igual que en el álbum (lugar, tamaño e ícono)', (
    tester,
  ) async {
    final app = await openPhoto(tester, screen: const Size(1280, 900));
    final inPhoto = tester.getRect(find.byTooltip('Volver'));
    final iconInPhoto = tester.getSize(find.byIcon(Icons.chevron_left).first);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.album('a1'));

    expect(tester.getRect(find.byTooltip('Volver')), inPhoto);
    expect(tester.getSize(find.byIcon(Icons.chevron_left).first), iconInPhoto);
  });

  testWidgets('tocar "Volver" regresa al álbum, aunque se haya bajado', (
    tester,
  ) async {
    final app = await openPhoto(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.album('a1'));
  });

  testWidgets('el dueño edita también las de otros', (tester) async {
    await openPhoto(tester, photoId: 'f2');

    expect(button('Editar'), findsOneWidget);
  });

  testWidgets('si ya es la portada, dice "Es la portada" desactivado', (
    tester,
  ) async {
    await openPhoto(tester, cover: const AlbumCover.photo('f3'));

    final cover = tester.widget<OutlinedButton>(button('Es la portada'));
    expect(cover.onPressed, isNull);
  });

  testWidgets('editor: borra solo las suyas, sin portada (RN-54)', (
    tester,
  ) async {
    await openPhoto(tester, role: AlbumRole.editor);
    expect(button('Borrar'), findsOneWidget);
    expect(button('Editar'), findsOneWidget);
    expect(button('Usar como portada'), findsNothing);

    await tester.fling(find.byType(PageView), const Offset(-600, 0), 2000);
    await tester.pumpAndSettle();

    expect(find.text('FEBRERO DE 2026'), findsOneWidget);
    expect(find.text('Subida por Ana Ríos'), findsOneWidget);
    expect(button('Borrar'), findsNothing);
    expect(button('Editar'), findsNothing);
    expect(button('Descargar'), findsOneWidget);
  });

  testWidgets('lector: solo "Descargar"', (tester) async {
    await openPhoto(tester, role: AlbumRole.viewer);

    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(button('Descargar'), findsOneWidget);
  });

  group('descargar (A4c)', () {
    testWidgets('guarda la foto y avisa', (tester) async {
      final app = await openPhoto(tester, role: AlbumRole.viewer);

      await tester.tap(button('Descargar'));
      await tester.pumpAndSettle();

      expect(app.photos.downloads, [('a1', 'f3')]);
      expect(app.saver.saved, hasLength(1));
      expect(find.text('Foto guardada en tu teléfono.'), findsOneWidget);
    });

    testWidgets('mientras baja, el botón espera y no acepta otro toque', (
      tester,
    ) async {
      final pending = Completer<ApiFile>();
      final photos = threePhotos()..onDownload = (_) => pending.future;
      final app = await openPhoto(tester, photos: photos);

      await tester.tap(button('Descargar'));
      await tester.pump();

      final busy = find.ancestor(
        of: find.byType(CircularProgressIndicator),
        matching: find.byType(OutlinedButton),
      );
      expect(tester.widget<OutlinedButton>(busy).onPressed, isNull);
      expect(find.bySemanticsLabel('Descargar, cargando'), findsOneWidget);

      pending.complete((bytes: Uint8List.fromList([1]), contentType: null));
      await tester.pumpAndSettle();
      expect(app.photos.downloads, hasLength(1));
    });

    testWidgets('sin conexión, lo dice en un aviso', (tester) async {
      final photos = threePhotos()
        ..onDownload = (_) async => throw const ApiError(ApiErrorCode.network);
      final app = await openPhoto(tester, photos: photos);

      await tester.tap(button('Descargar'));
      await tester.pumpAndSettle();

      expect(app.saver.saved, isEmpty);
      expect(
        find.text(
          'No se pudo descargar la foto. Revisa tu conexión e inténtalo de '
          'nuevo.',
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('una foto de una cuenta eliminada lo dice', (tester) async {
    await openPhoto(tester, photoId: 'f1');

    expect(find.text('31 DE DICIEMBRE DE 2025'), findsOneWidget);
    expect(find.text('Subida por una cuenta eliminada'), findsOneWidget);
  });

  testWidgets('"Usar como portada" la pone y avisa en la foto', (tester) async {
    final photos = threePhotos()
      ..onSetCover = (photoId) async => fakeAlbum('Viaje', id: 'a1');
    final app = await openPhoto(tester, photos: photos);

    await tapVisible(tester, button('Usar como portada'));

    expect(app.photos.coverChoices, [('a1', 'f3')]);
    expect(find.text('Portada actualizada.'), findsOneWidget);
  });

  testWidgets('borrar: confirma, borra y vuelve al álbum con el aviso', (
    tester,
  ) async {
    final app = await openPhoto(tester, cover: const AlbumCover.photo('f3'));

    await tester.tap(button('Borrar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Borrar esta foto del álbum?'), findsOneWidget);
    expect(
      find.text('Es la portada: el álbum quedará sin portada.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Borrar foto'));
    await tester.pumpAndSettle();

    expect(app.photos.deletes, [('a1', 'f3')]);
    expect(app.location, AppRoutes.album('a1'));
    expect(find.text('Foto borrada.'), findsOneWidget);
    expect(find.byType(PhotoThumbnail), findsNWidgets(2));
  });

  testWidgets('borrar con 403 se queda en la hoja con el motivo', (
    tester,
  ) async {
    final photos = threePhotos()
      ..onDelete = (_) async =>
          throw const ApiError(ApiErrorCode.albumPermissionDenied);
    final app = await openPhoto(tester, photos: photos);

    await tester.tap(button('Borrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Borrar foto'));
    await tester.pumpAndSettle();

    expect(find.text('Solo puedes borrar las fotos que subiste.'), findsOne);
    expect(app.location, AppRoutes.albumPhoto('a1', 'f3'));
  });

  testWidgets('una foto que ya no está lo dice', (tester) async {
    await openPhoto(tester, photoId: 'borrada');

    expect(find.text('Esa foto ya no está en el álbum.'), findsOneWidget);
  });

  testWidgets('PC: flechas a los lados y el teclado', (tester) async {
    final app = await openPhoto(tester, screen: const Size(1280, 900));
    expect(find.byTooltip('Foto anterior'), findsNothing);

    await tester.tap(find.byTooltip('Foto siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('FEBRERO DE 2026'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('31 DE DICIEMBRE DE 2025'), findsOneWidget);
    expect(find.byTooltip('Foto siguiente'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.album('a1'));
  });

  testWidgets('si llega una foto más nueva, sigue mostrando la misma', (
    tester,
  ) async {
    final app = await openPhoto(tester, photoId: 'f2');
    expect(find.text('FEBRERO DE 2026'), findsOneWidget);

    // Termina una subida pendiente con fecha más nueva: va antes en la lista.
    app.container.read(albumPhotosProvider('a1').notifier).add([
      fakePhoto('nueva', takenOn: const PhotoDate(2026, 4, 1)),
    ]);
    await tester.pumpAndSettle();

    Finder image(String id) => find.byWidgetPredicate(
      (widget) => widget is Image && widget.image == FakeImage('a1/$id/file'),
    );
    expect(image('f2'), findsOneWidget);
    expect(image('f3'), findsNothing);
    expect(find.text('FEBRERO DE 2026'), findsOneWidget);
  });

  testWidgets('las flechas del teclado tras quitarse la foto no fallan', (
    tester,
  ) async {
    final app = await openPhoto(tester, screen: const Size(1280, 900));
    // Se borra mientras se ve (por ejemplo, la hoja todavía se cierra).
    app.container.read(albumPhotosProvider('a1').notifier).remove('f3');
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Esa foto ya no está en el álbum.'), findsOneWidget);
  });

  group('lugar y editar (HU-22, HU-24)', () {
    FakePhotosRepository withPlace() => FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(
        items: [
          fakePhoto('f3', by: me, location: fakeCusco),
          fakePhoto('f2', by: 'luis.rios', takenOn: const PhotoDate(2026, 2)),
        ],
        nextCursor: null,
      );

    testWidgets('una foto con lugar muestra el mapa y el nombre', (
      tester,
    ) async {
      await openPhoto(tester, photos: withPlace());

      expect(find.byType(PhotoPlaceCard), findsOneWidget);
      expect(find.text('Machu Picchu, Cusco'), findsOneWidget);
      expect(find.text('© colaboradores de OpenStreetMap'), findsOneWidget);
    });

    testWidgets('sin lugar no hay mapa', (tester) async {
      await openPhoto(tester);

      expect(find.byType(PhotoPlaceCard), findsNothing);
    });

    testWidgets('"Editar" abre la hoja; sin cambios no se guarda', (
      tester,
    ) async {
      await openPhoto(tester, photos: withPlace());

      await tapVisible(tester, button('Editar'));

      expect(find.text('Editar foto'), findsOneWidget);
      expect(find.text('LUGAR · OPCIONAL'), findsOneWidget);
      expect(find.text('12 de marzo de 2026'), findsOneWidget);
      final save = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Guardar cambios'),
      );
      expect(save.onPressed, isNull);
    });

    testWidgets('quitar el lugar y guardar: se cierra, avisa y sin mapa', (
      tester,
    ) async {
      final app = await openPhoto(tester, photos: withPlace());
      await tapVisible(tester, button('Editar'));

      final sheet = find.byType(EditPhotoSheet);
      await tapVisible(
        tester,
        find.descendant(of: sheet, matching: find.byTooltip('Quitar lugar')),
      );
      await tapVisible(tester, find.text('Guardar cambios'));

      final changes = app.photos.updates.single.$3;
      expect(changes.locationChanged, isTrue);
      expect(changes.location, isNull);
      expect(changes.date, isNull);
      expect(find.byType(EditPhotoSheet), findsNothing);
      expect(find.text('Foto actualizada.'), findsOneWidget);
      expect(find.byType(PhotoPlaceCard), findsNothing);
    });

    testWidgets('un 403 deja la hoja abierta con el motivo', (tester) async {
      final photos = withPlace()
        ..onUpdate = (_, _) async =>
            throw const ApiError(ApiErrorCode.albumPermissionDenied);
      await openPhoto(tester, photos: photos);
      await tapVisible(tester, button('Editar'));
      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(EditPhotoSheet),
          matching: find.byTooltip('Quitar lugar'),
        ),
      );

      await tapVisible(tester, find.text('Guardar cambios'));

      expect(find.byType(EditPhotoSheet), findsOneWidget);
      expect(
        find.text('Solo puedes cambiar las fotos que subiste.'),
        findsOneWidget,
      );
    });
  });
}
