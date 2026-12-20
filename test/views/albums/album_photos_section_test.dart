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
import '../signed_in_app.dart';

void main() {
  /// Abre el álbum [role] directo por su ruta, con las fotos de [photos].
  Future<SignedInApp> openAlbum(
    WidgetTester tester, {
    AlbumRole role = AlbumRole.owner,
    FakePhotosRepository? photos,
    Size? screen,
    PhotoOrder order = PhotoOrder.takenDesc,
    FakeAlbumsRepository? albums,
  }) async {
    if (screen != null) {
      tester.view
        ..physicalSize = screen
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    albums ??= FakeAlbumsRepository();
    albums.onAlbum = (id) async =>
        fakeAlbum('Viaje', id: id, role: role, photoOrder: order);
    final app = await SignedInApp.pump(tester, albums: albums, photos: photos);
    app.container.read(routerProvider).go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    return app;
  }

  final subirFotos = find.widgetWithText(OutlinedButton, 'Subir fotos');

  for (final role in [AlbumRole.owner, AlbumRole.editor]) {
    testWidgets('${role.label}: "Subir fotos", "FOTOS" y la cuadrícula', (
      tester,
    ) async {
      await openAlbum(tester, role: role);

      expect(subirFotos, findsOneWidget);
      expect(find.text('FOTOS'), findsOneWidget);
      expect(find.byType(PhotoTile), findsNWidgets(2));
      // Con todo cargado, dice la posición y que el toque la abre.
      expect(
        tester.getSemantics(find.byType(PhotoTile).last),
        isSemantics(
          label: 'Foto del 12 de marzo de 2026, 2 de 2',
          isButton: true,
          hasTapAction: true,
          onTapHint: 'Abrir',
        ),
      );
      expect(find.byType(ViewerNoticeCard), findsNothing);
    });
  }

  testWidgets('una foto con lugar lleva la insignia, sin leyenda', (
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

    expect(find.text('lugar'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(PhotoTile).first,
        matching: find.byIcon(Icons.location_on_outlined),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(PhotoTile).last,
        matching: find.byIcon(Icons.location_on_outlined),
      ),
      findsNothing,
    );
    expect(
      tester.getSemantics(find.byType(PhotoTile).first),
      isSemantics(
        label: 'Foto del 12 de marzo de 2026, con lugar guardado, 1 de 2',
        isButton: true,
        hasTapAction: true,
        onTapHint: 'Abrir',
      ),
    );
  });

  testWidgets('lector: la tarjeta y sin "Subir fotos"', (tester) async {
    await openAlbum(tester, role: AlbumRole.viewer);

    expect(find.text(ViewerNoticeCard.text), findsOneWidget);
    expect(subirFotos, findsNothing);
    expect(find.byType(PhotoTile), findsNWidgets(2));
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

    expect(find.byType(PhotoTile), findsOneWidget);
  });

  testWidgets('"Cargar más" pide la página siguiente', (tester) async {
    final photos = FakePhotosRepository()
      ..onPhotos = (cursor) async => cursor == null
          ? PhotoPage(items: [fakePhoto('f2')], nextCursor: 'c1')
          : PhotoPage(items: [fakePhoto('f1')], nextCursor: null);
    await openAlbum(tester, photos: photos);
    // Si faltan páginas el total no se sabe: sin "1 de 1".
    expect(
      find.bySemanticsLabel('Foto del 12 de marzo de 2026'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Cargar más'));
    await tester.tap(find.text('Cargar más'));
    await tester.pumpAndSettle();

    expect(photos.photoCalls.last, ('a1', 'c1'));
    expect(find.byType(PhotoTile), findsNWidgets(2));
    expect(find.text('Cargar más'), findsNothing);
  });

  testWidgets('teléfono: 3 columnas de 104 px', (tester) async {
    await openAlbum(tester, screen: const Size(390, 844));

    final size = tester.getSize(find.byType(PhotoTile).first);
    // 390 − 40 de márgenes − 2 × 5 de separación, en tres.
    expect(size.width, closeTo(340 / 3, 0.01));
    expect(size.height, 104);
  });

  testWidgets('PC: celdas de 150 px y "Subir fotos" junto al nombre', (
    tester,
  ) async {
    await openAlbum(tester, screen: const Size(1280, 900));

    final tile = tester.getSize(find.byType(PhotoTile).first);
    expect(tile.height, 150);
    expect(tile.width, lessThanOrEqualTo(150));
    final title = tester.getCenter(find.text('Viaje'));
    final button = tester.getCenter(subirFotos);
    expect(button.dy, closeTo(title.dy, 20));
    expect(button.dx, greaterThan(title.dx));
  });

  group('orden de las fotos (A4e, HU-29)', () {
    final orderButton = find.widgetWithText(TextButton, 'Más recientes');

    testWidgets('dueño: toca el orden, ve los cuatro modos y elige otro', (
      tester,
    ) async {
      final albums = FakeAlbumsRepository();
      await openAlbum(tester, albums: albums);
      albums.onUpdate = (id, changes) async =>
          fakeAlbum('Viaje', id: id, photoOrder: changes.photoOrder!);

      expect(
        tester.getSemantics(orderButton),
        isSemantics(label: 'Orden: más recientes', isButton: true),
      );
      await tester.tap(orderButton);
      await tester.pumpAndSettle();

      expect(find.text('Ordenar fotos'), findsOneWidget);
      for (final order in PhotoOrder.values) {
        expect(find.text(order.label), findsOneWidget);
      }
      expect(find.text('Ordenar a mano'), findsOneWidget);
      expect(
        tester.getSemantics(
          find
              .ancestor(
                of: find.text(PhotoOrder.takenDesc.label),
                matching: find.byType(Semantics),
              )
              .first,
        ),
        isSemantics(isSelected: true, isInMutuallyExclusiveGroup: true),
      );

      albums.onAlbum = (id) async =>
          fakeAlbum('Viaje', id: id, photoOrder: PhotoOrder.takenAsc);
      await tester.tap(find.text(PhotoOrder.takenAsc.label));
      await tester.pumpAndSettle();

      expect(find.text('Ordenar fotos'), findsNothing);
      expect(albums.updates.single.$2.photoOrder, PhotoOrder.takenAsc);
      expect(find.widgetWithText(TextButton, 'Más antiguas'), findsOneWidget);
      expect(find.text('Orden de las fotos cambiado.'), findsOneWidget);
    });

    testWidgets('editor sin "Personalizado": el orden es solo texto', (
      tester,
    ) async {
      await openAlbum(tester, role: AlbumRole.editor);

      expect(orderButton, findsNothing);
      expect(find.text('Más recientes'), findsOneWidget);
      expect(find.bySemanticsLabel('Orden: más recientes'), findsOneWidget);
    });

    testWidgets('editor en "Personalizado": solo "Ordenar a mano" (P5)', (
      tester,
    ) async {
      await openAlbum(tester, role: AlbumRole.editor, order: PhotoOrder.custom);

      await tester.tap(find.widgetWithText(TextButton, 'Personalizado'));
      await tester.pumpAndSettle();

      expect(find.text('Ordenar a mano'), findsOneWidget);
      expect(find.text(PhotoOrder.takenAsc.label), findsNothing);
      expect(
        find.text('El dueño eligió el orden «Personalizado».'),
        findsOneWidget,
      );
    });

    testWidgets('lector: el orden es solo texto, aun en "Personalizado"', (
      tester,
    ) async {
      await openAlbum(tester, role: AlbumRole.viewer, order: PhotoOrder.custom);

      expect(find.byType(TextButton), findsNothing);
      expect(find.text('Personalizado'), findsOneWidget);
    });
  });
}
