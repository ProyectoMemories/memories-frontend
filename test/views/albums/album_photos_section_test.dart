import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/views/albums/photo_grid.dart';
import 'package:memories/views/albums/viewer_notice_card.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../../view_models/albums/texts_fakes.dart';
import '../signed_in_app.dart';

void main() {
  /// Abre el álbum [role] directo por su ruta, con las fotos de [photos].
  Future<SignedInApp> openAlbum(
    WidgetTester tester, {
    AlbumRole role = AlbumRole.owner,
    FakePhotosRepository? photos,
    Size? screen,
    FakeAlbumsRepository? albums,
  }) async {
    if (screen != null) {
      tester.view
        ..physicalSize = screen
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    albums ??= FakeAlbumsRepository();
    albums.onAlbum = (id) async => fakeAlbum('Viaje', id: id, role: role);
    final app = await SignedInApp.pump(tester, albums: albums, photos: photos);
    app.container.read(routerProvider).go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    return app;
  }

  final subirFotos = find.widgetWithText(OutlinedButton, 'Subir fotos');

  /// Las miniaturas, en la cuadrícula normal o en la que se arrastra.
  final tiles = find.byType(PhotoThumbnail);

  for (final role in [AlbumRole.owner, AlbumRole.editor]) {
    testWidgets('${role.label}: "Subir fotos", "FOTOS" y la cuadrícula', (
      tester,
    ) async {
      await openAlbum(tester, role: role);

      expect(subirFotos, findsOneWidget);
      expect(find.text('FOTOS'), findsOneWidget);
      expect(tiles, findsNWidgets(2));
      // Con todo cargado, dice la posición y que el toque la abre.
      expect(
        tester.getSemantics(tiles.last),
        isSemantics(
          label: 'Foto del 12 de marzo de 2026, 2 de 2',
          isButton: true,
          hasTapAction: true,
        ),
      );
      expect(find.byType(ViewerNoticeCard), findsNothing);
    });
  }

  testWidgets('una foto con lugar lleva la insignia y la leyenda "lugar"', (
    tester,
  ) async {
    await openAlbum(
      tester,
      photos: FakePhotosRepository()
        ..onPhotos = (_) async => PhotoPage(
          items: [
            fakePhoto('f2', location: fakeCusco),
            fakePhoto('f1'),
          ],
          nextCursor: null,
        ),
    );

    // P3 de A5: la leyenda dice solo lo que hay.
    expect(find.text('lugar'), findsOneWidget);
    expect(find.text('texto'), findsNothing);
    expect(
      find.descendant(
        of: tiles.first,
        matching: find.byIcon(Icons.location_on_outlined),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: tiles.last,
        matching: find.byIcon(Icons.location_on_outlined),
      ),
      findsNothing,
    );
    expect(
      tester.getSemantics(tiles.first),
      isSemantics(
        label: 'Foto del 12 de marzo de 2026, con lugar guardado, 1 de 2',
        isButton: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('una foto con texto lleva su ícono a la izquierda (A5)', (
    tester,
  ) async {
    await openAlbum(
      tester,
      photos: FakePhotosRepository()
        ..onPhotos = (_) async => PhotoPage(
          items: [
            fakePhoto(
              'f2',
              location: fakeCusco,
              description: fakeText('d1', photoId: 'f2'),
            ),
            fakePhoto('f1'),
          ],
          nextCursor: null,
        ),
    );

    expect(find.text('texto'), findsOneWidget);
    expect(find.text('lugar'), findsOneWidget);
    final text = find.descendant(
      of: tiles.first,
      matching: find.byIcon(Icons.notes),
    );
    final place = find.descendant(
      of: tiles.first,
      matching: find.byIcon(Icons.location_on_outlined),
    );
    expect(tester.getCenter(text).dx, lessThan(tester.getCenter(place).dx));
    expect(
      find.descendant(of: tiles.last, matching: find.byIcon(Icons.notes)),
      findsNothing,
    );
    expect(
      tester.getSemantics(tiles.first),
      isSemantics(
        label:
            'Foto del 12 de marzo de 2026, con texto, con lugar guardado, '
            '1 de 2',
        isButton: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('lector: la tarjeta y sin "Subir fotos"', (tester) async {
    await openAlbum(tester, role: AlbumRole.viewer);

    expect(find.text(ViewerNoticeCard.text), findsOneWidget);
    expect(subirFotos, findsNothing);
    expect(find.byType(PhotoTile), findsNWidgets(2));
    expect(
      tester.getSemantics(find.byType(PhotoTile).first),
      isSemantics(isButton: true, hasTapAction: true, onTapHint: 'Abrir'),
    );
  });

  testWidgets('sin fotos: el dueño ve cómo subir la primera', (tester) async {
    final photos = FakePhotosRepository()
      ..onPhotos = (_) async => const PhotoPage(items: [], nextCursor: null);

    await openAlbum(tester, photos: photos);

    expect(find.text('Todavía no hay fotos.'), findsOneWidget);
    expect(find.text('Sube la primera con «Subir fotos».'), findsOneWidget);
  });

  testWidgets('sin fotos: el lector no ve la invitación a subir', (
    tester,
  ) async {
    final photos = FakePhotosRepository()
      ..onPhotos = (_) async => const PhotoPage(items: [], nextCursor: null);

    await openAlbum(tester, role: AlbumRole.viewer, photos: photos);

    expect(find.text('Todavía no hay fotos.'), findsOneWidget);
    expect(find.text('Sube la primera con «Subir fotos».'), findsNothing);
  });

  testWidgets('si fallan las fotos, el encabezado sigue y se reintenta', (
    tester,
  ) async {
    final photos = FakePhotosRepository()
      ..onPhotos = (_) async => throw const ApiError(ApiErrorCode.network);
    await openAlbum(tester, photos: photos);

    expect(find.text('Viaje'), findsOneWidget);
    expect(find.text('No pudimos cargar las fotos.'), findsOneWidget);

    photos.onPhotos = (_) async =>
        PhotoPage(items: [fakePhoto('f1')], nextCursor: null);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(tiles, findsOneWidget);
  });

  testWidgets('"Cargar más" pide la página siguiente', (tester) async {
    final photos = FakePhotosRepository()
      ..onPhotos = (cursor) async => cursor == null
          ? PhotoPage(items: [fakePhoto('f2')], nextCursor: 'c1')
          : PhotoPage(items: [fakePhoto('f1')], nextCursor: null);
    // Con la tarjeta de recuerdos (M1c) "Cargar más" queda bajo el borde de
    // 800 × 600: se usa un alto de PC.
    await openAlbum(tester, photos: photos, screen: const Size(800, 1000));
    // Si faltan páginas el total no se sabe: sin "1 de 1".
    expect(
      find.bySemanticsLabel('Foto del 12 de marzo de 2026'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Cargar más'));
    await tester.tap(find.text('Cargar más'));
    await tester.pumpAndSettle();

    expect(photos.photoCalls.last, ('a1', 'c1'));
    expect(tiles, findsNWidgets(2));
    expect(find.text('Cargar más'), findsNothing);
  });

  testWidgets('teléfono: 3 columnas de 104 px', (tester) async {
    await openAlbum(tester, screen: const Size(390, 844));

    final size = tester.getSize(tiles.first);
    // 390 − 40 de márgenes − 2 × 5 de separación, en tres.
    expect(size.width, closeTo(340 / 3, 0.01));
    expect(size.height, 104);
  });

  testWidgets('PC: celdas de 150 px y "Subir fotos" junto al nombre', (
    tester,
  ) async {
    await openAlbum(tester, screen: const Size(1280, 900));

    final tile = tester.getSize(tiles.first);
    expect(tile.height, 150);
    expect(tile.width, lessThanOrEqualTo(150));
    final title = tester.getCenter(find.text('Viaje'));
    final button = tester.getCenter(subirFotos);
    expect(button.dy, closeTo(title.dy, 20));
    expect(button.dx, greaterThan(title.dx));
  });
}
