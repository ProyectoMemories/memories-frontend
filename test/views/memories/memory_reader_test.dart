import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/memories/memory_card.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart' show onePixelPng;
import '../../view_models/memories/memories_fakes.dart';
import '../signed_in_app.dart';

void main() {
  late FakeMemoriesRepository memories;

  /// Las páginas giran mientras cargan: `pumpAndSettle` no terminaría.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Las imágenes se decodifican fuera del reloj falso de la prueba.
  Future<void> loadImages(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await settle(tester);
  }

  Future<SignedInApp> openMemory(WidgetTester tester) async {
    final app = await SignedInApp.pump(
      tester,
      albums: FakeAlbumsRepository()
        ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, memoryCount: 2),
      memories: memories,
      startAt: AppRoutes.album('a1', memories: true),
    );
    app.container.read(routerProvider).push(AppRoutes.memory('a1', 'm1'));
    await settle(tester);
    return app;
  }

  setUp(() {
    memories = FakeMemoriesRepository()..imageBytes = onePixelPng;
    // Las páginas cargadas en otra prueba quedarían en la caché.
    imageCache.clear();
  });

  testWidgets('tocar una tarjeta abre el recuerdo', (tester) async {
    final app = await SignedInApp.pump(
      tester,
      albums: FakeAlbumsRepository()
        ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, memoryCount: 2),
      memories: memories,
      startAt: AppRoutes.album('a1', memories: true),
    );

    await tester.ensureVisible(find.byType(MemoryCard).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MemoryCard).last);
    await settle(tester);

    expect(app.location, '/albums/a1/memories/m1');
    expect(find.text('Amanecer en Machu Picchu'), findsOneWidget);
  });

  testWidgets('un libro: título, autor, flechas y "Página N de M"', (
    tester,
  ) async {
    await openMemory(tester);

    expect(find.text('Amanecer en Machu Picchu'), findsOneWidget);
    expect(find.textContaining('Ana Ríos'), findsOneWidget);
    expect(find.text('Página 1 de 4'), findsOneWidget);
    expect(find.bySemanticsLabel('Página 1 de 4'), findsOneWidget);

    // En la primera no se puede ir atrás.
    final previous = find.widgetWithIcon(IconButton, Icons.chevron_left).last;
    expect(tester.widget<IconButton>(previous).onPressed, isNull);

    await tester.tap(find.byTooltip('Página siguiente'));
    await settle(tester);
    expect(find.text('Página 2 de 4'), findsOneWidget);

    await tester.tap(find.byTooltip('Página anterior'));
    await settle(tester);
    expect(find.text('Página 1 de 4'), findsOneWidget);
  });

  testWidgets('un libro se pasa deslizando y en la última no hay más', (
    tester,
  ) async {
    memories.onGet = (id) async => fakeMemory(id, pageCount: 2);
    await openMemory(tester);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await settle(tester);

    expect(find.text('Página 2 de 2'), findsOneWidget);
    final next = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.chevron_right),
        matching: find.byType(IconButton),
      ),
    );
    expect(next.onPressed, isNull);
  });

  testWidgets('un collage: una sola imagen, sin flechas ni contador', (
    tester,
  ) async {
    memories.onGet = (id) async =>
        fakeMemory(id, type: MemoryType.collage, pageCount: 1);
    await openMemory(tester);
    await loadImages(tester);

    expect(find.bySemanticsLabel('Página 1 de 1'), findsOneWidget);
    expect(find.byTooltip('Página siguiente'), findsNothing);
    expect(find.textContaining('Página 1 de'), findsNothing);
  });

  testWidgets('si una página no carga, "Reintentar" la vuelve a pedir', (
    tester,
  ) async {
    memories.imageBytes = null;
    await openMemory(tester);
    await loadImages(tester);
    expect(find.text('No pudimos cargar esta página.'), findsOneWidget);

    memories.imageBytes = onePixelPng;
    await tester.tap(find.text('Reintentar'));
    await loadImages(tester);

    expect(find.text('No pudimos cargar esta página.'), findsNothing);
    expect(find.bySemanticsLabel('Página 1 de 4'), findsOneWidget);
  });

  testWidgets('"Volver" regresa a la pestaña Recuerdos', (tester) async {
    final app = await openMemory(tester);

    await tester.tap(find.byTooltip('Volver'));
    await settle(tester);

    expect(app.location, '/albums/a1');
    expect(find.text('RECUERDOS · 2'), findsOneWidget);
  });
}
