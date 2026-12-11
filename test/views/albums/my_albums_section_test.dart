import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/views/albums/album_card.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../signed_in_app.dart';

FakeAlbumsRepository albumsWith(List<Album> items, {String? nextCursor}) =>
    FakeAlbumsRepository()
      ..onList = (_) async => AlbumPage(items: items, nextCursor: nextCursor);

void main() {
  testWidgets('muestra mis álbumes con su categoría y su fecha', (
    tester,
  ) async {
    await SignedInApp.pump(
      tester,
      albums: albumsWith([
        fakeAlbum(
          'Viaje de promoción',
          dates: AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
        ),
        fakeAlbum(
          'Familia',
          category: const AlbumCategory.base(AlbumBaseCategory.family),
        ),
      ]),
    );

    expect(find.text('MIS ÁLBUMES'), findsOneWidget);
    expect(find.text('COMPARTIDOS CONMIGO'), findsNothing);
    expect(find.byType(AlbumCard), findsNWidgets(2));
    expect(find.text('Viaje de promoción'), findsOneWidget);
    expect(find.text('Viajes'), findsOneWidget);
    expect(find.text('12–16 mar 2026'), findsOneWidget);
  });

  testWidgets('los compartidos van aparte, con mi rol', (tester) async {
    await SignedInApp.pump(
      tester,
      albums: albumsWith([
        fakeAlbum('Mío'),
        fakeAlbum('Los del cole', role: AlbumRole.viewer),
      ]),
    );

    expect(find.text('COMPARTIDOS CONMIGO'), findsOneWidget);
    expect(find.text('Lector'), findsOneWidget);
  });

  testWidgets('la tarjeta se lee como un botón, con la fecha completa', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await SignedInApp.pump(
      tester,
      albums: albumsWith([
        fakeAlbum(
          'Viaje',
          dates: AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
        ),
      ]),
    );

    expect(
      tester.getSemantics(find.byType(AlbumCard)),
      isSemantics(
        isButton: true,
        label: 'Viaje, Viajes, del 12 al 16 de marzo de 2026',
      ),
    );
    handle.dispose();
  });

  testWidgets('tocar una tarjeta abre el álbum', (tester) async {
    final app = await SignedInApp.pump(
      tester,
      albums: albumsWith([fakeAlbum('Viaje', id: 'a1')]),
    );

    await tester.tap(find.byType(AlbumCard));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.album('a1'));
  });

  testWidgets('sin álbumes invita a crear el primero', (tester) async {
    final app = await SignedInApp.pump(tester, albums: albumsWith([]));

    expect(find.text('Todavía no tienes álbumes.'), findsOneWidget);
    await tester.tap(find.text('Crear mi primer álbum'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.newAlbum);
  });

  testWidgets('mientras carga, un indicador', (tester) async {
    final pending = Completer<AlbumPage>();
    await SignedInApp.pump(
      tester,
      albums: FakeAlbumsRepository()..onList = (_) => pending.future,
      settle: false,
    );

    expect(find.bySemanticsLabel('Cargando álbumes'), findsOneWidget);
    pending.complete(const AlbumPage(items: [], nextCursor: null));
    await tester.pumpAndSettle();
  });

  testWidgets('si falla, "Reintentar" vuelve a pedir', (tester) async {
    final albums = FakeAlbumsRepository()
      ..onList = (_) async => throw const ApiError(ApiErrorCode.network);
    await SignedInApp.pump(tester, albums: albums);

    expect(find.text('No pudimos cargar tus álbumes.'), findsOneWidget);
    albums.onList = (_) async =>
        AlbumPage(items: [fakeAlbum('Viaje')], nextCursor: null);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.byType(AlbumCard), findsOneWidget);
  });

  testWidgets('"Cargar más" trae la página siguiente', (tester) async {
    final albums = FakeAlbumsRepository()
      ..onList = (cursor) async => cursor == null
          ? AlbumPage(items: [fakeAlbum('Uno')], nextCursor: 'c1')
          : AlbumPage(items: [fakeAlbum('Dos')], nextCursor: null);
    await SignedInApp.pump(tester, albums: albums);

    await tester.tap(find.text('Cargar más'));
    await tester.pumpAndSettle();

    expect(find.byType(AlbumCard), findsNWidgets(2));
    expect(find.text('Cargar más'), findsNothing);
  });

  testWidgets('en PC van 3 por fila', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await SignedInApp.pump(
      tester,
      albums: albumsWith([fakeAlbum('A'), fakeAlbum('B'), fakeAlbum('C')]),
    );

    // Arriba de cada tarjeta, sin contar el giro de la polaroid.
    final tops = [
      for (final element in find.byType(AlbumCard).evaluate())
        tester.getTopLeft(find.byWidget(element.widget)).dy,
    ];
    expect(tops, hasLength(3));
    expect(tops.toSet(), hasLength(1));
  });

  testWidgets('"Álbum borrado" se muestra al volver a Inicio', (tester) async {
    final app = await SignedInApp.pump(tester);

    app.container
        .read(albumNoticeProvider.notifier)
        .show(albumDeletedNotice, AlbumNoticePlace.home);
    await tester.pumpAndSettle();

    expect(find.text('Álbum borrado'), findsOneWidget);
  });
}
