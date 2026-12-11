import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../signed_in_app.dart';
import 'album_test_helpers.dart';

void main() {
  Future<SignedInApp> openNew(
    WidgetTester tester, {
    FakeAlbumsRepository? albums,
  }) async {
    final app = await SignedInApp.pump(tester, albums: albums);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    return app;
  }

  testWidgets('"Nuevo álbum" tiene los campos del mockup', (tester) async {
    await openNew(tester);

    expect(find.text('Nuevo álbum'), findsOneWidget);
    expect(find.text('NOMBRE DEL ÁLBUM'), findsOneWidget);
    expect(find.text('CATEGORÍA'), findsOneWidget);
    for (final base in AlbumBaseCategory.values) {
      expect(find.text(base.label), findsOneWidget);
    }
    expect(find.text('Personalizada'), findsOneWidget);
    expect(find.text('FECHA · OPCIONAL'), findsOneWidget);
    expect(find.text('Sin fecha'), findsOneWidget);
    expect(find.text('DESCRIPCIÓN · OPCIONAL'), findsOneWidget);
    expect(find.text('Crear álbum'), findsOneWidget);
  });

  testWidgets('crear: manda los datos, entra al álbum y avisa', (tester) async {
    final albums = FakeAlbumsRepository();
    final app = await openNew(tester, albums: albums);

    await tester.enterText(fieldLabeled('Nombre del álbum'), 'Promo');
    await tapVisible(tester, find.text('Viajes'));
    await tapVisible(tester, find.text('Rango'));
    await pickAlbumDate(tester, 'Desde', DateTime(2026, 3, 12));
    await pickAlbumDate(tester, 'Hasta', DateTime(2026, 3, 16));
    await tester.enterText(fieldLabeled('Descripción · opcional'), 'Cusco');
    await tapVisible(tester, find.text('Crear álbum'));

    final draft = albums.creates.single;
    expect(draft.name, 'Promo');
    expect(draft.category, const AlbumCategory.base(AlbumBaseCategory.travel));
    expect(
      draft.dates,
      AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
    );
    expect(draft.description, 'Cusco');
    expect(app.location, AppRoutes.album('nuevo'));
    expect(find.text('Álbum creado'), findsOneWidget);
  });

  testWidgets('personalizada: abre su campo y se manda', (tester) async {
    final albums = FakeAlbumsRepository();
    await openNew(tester, albums: albums);

    await tester.enterText(fieldLabeled('Nombre del álbum'), 'Cole');
    await tapVisible(tester, find.text('Personalizada'));
    await tester.enterText(fieldLabeled('Nombre de la categoría'), 'Colegio');
    await tapVisible(tester, find.text('Crear álbum'));

    expect(
      albums.creates.single.category,
      const AlbumCategory.custom('Colegio'),
    );
  });

  testWidgets('vacío: dice qué falta y no envía', (tester) async {
    final albums = FakeAlbumsRepository();
    await openNew(tester, albums: albums);

    await tapVisible(tester, find.text('Crear álbum'));

    expect(find.text('Escribe el nombre del álbum.'), findsOneWidget);
    expect(find.text('Elige una categoría.'), findsOneWidget);
    expect(albums.creates, isEmpty);
  });

  testWidgets('nombre repetido: el error va en el nombre', (tester) async {
    final albums = FakeAlbumsRepository()
      ..onCreate = (_) async =>
          throw const ApiError(ApiErrorCode.albumNameTaken);
    await openNew(tester, albums: albums);

    await tester.enterText(fieldLabeled('Nombre del álbum'), 'Los Paz');
    await tapVisible(tester, find.text('Familia'));
    await tapVisible(tester, find.text('Crear álbum'));

    expect(find.text('Ya tienes un álbum con ese nombre.'), findsOneWidget);
  });

  testWidgets('mientras guarda, cerrar no hace nada', (tester) async {
    final slow = Completer<Album>();
    final albums = FakeAlbumsRepository()..onCreate = (_) => slow.future;
    final app = await openNew(tester, albums: albums);

    await tester.enterText(fieldLabeled('Nombre del álbum'), 'Promo');
    await tapVisible(tester, find.text('Viajes'));
    await tester.tap(find.text('Crear álbum'));
    await tester.pump();
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pump();

    expect(app.location, AppRoutes.newAlbum);
    slow.complete(fakeAlbum('Promo', id: 'nuevo'));
    await tester.pumpAndSettle();
  });

  testWidgets('cerrar vuelve a Inicio sin crear nada', (tester) async {
    final albums = FakeAlbumsRepository();
    final app = await openNew(tester, albums: albums);

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.home);
    expect(albums.creates, isEmpty);
  });

  group('editar', () {
    final viaje = fakeAlbum(
      'Viaje',
      id: 'a1',
      description: 'Cusco',
      dates: AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
    );

    Future<SignedInApp> openEdit(
      WidgetTester tester,
      FakeAlbumsRepository albums,
    ) async {
      albums.onAlbum = (_) async => viaje;
      final app = await SignedInApp.pump(tester, albums: albums);
      app.container.read(routerProvider)
        ..go(AppRoutes.album('a1'))
        ..push(AppRoutes.editAlbum('a1'));
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('arranca con los datos del álbum', (tester) async {
      await openEdit(tester, FakeAlbumsRepository());

      expect(find.text('Editar álbum'), findsOneWidget);
      expect(find.text('Viaje'), findsWidgets);
      expect(find.text('Cusco'), findsOneWidget);
      expect(find.text('12/03/2026'), findsOneWidget);
      expect(find.text('16/03/2026'), findsOneWidget);
      expect(find.text('Guardar cambios'), findsOneWidget);
    });

    testWidgets('sin cambios vuelve sin llamar a la API', (tester) async {
      final albums = FakeAlbumsRepository();
      final app = await openEdit(tester, albums);

      await tapVisible(tester, find.text('Guardar cambios'));

      expect(albums.updates, isEmpty);
      expect(app.location, AppRoutes.album('a1'));
    });

    testWidgets('quitar la fecha guarda, vuelve y avisa', (tester) async {
      final albums = FakeAlbumsRepository();
      final app = await openEdit(tester, albums);

      await tapVisible(tester, find.text('Sin fecha'));
      await tapVisible(tester, find.text('Guardar cambios'));

      expect(albums.updates.single.$2.dates, (value: null));
      expect(app.location, AppRoutes.album('a1'));
      expect(find.text('Álbum actualizado'), findsOneWidget);
    });

    testWidgets('si ya no existe: "no disponible" y vuelve a Inicio', (
      tester,
    ) async {
      final albums = FakeAlbumsRepository()
        ..onAlbum = (_) async => throw const ApiError(ApiErrorCode.notFound);
      final app = await SignedInApp.pump(tester, albums: albums);
      app.container.read(routerProvider).go(AppRoutes.editAlbum('a1'));
      await tester.pumpAndSettle();

      expect(find.text('Este álbum ya no está disponible.'), findsOneWidget);
      await tapVisible(tester, find.text('Volver a Inicio'));
      expect(app.location, AppRoutes.home);
    });
  });
}
