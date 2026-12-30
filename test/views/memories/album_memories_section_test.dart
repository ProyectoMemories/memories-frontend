import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/memories/memory_card.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/memories/memories_fakes.dart';
import '../signed_in_app.dart';

void main() {
  late FakeMemoriesRepository memories;

  /// El álbum abierto en la pestaña Recuerdos.
  Future<SignedInApp> openMemories(
    WidgetTester tester, {
    AlbumRole role = AlbumRole.owner,
    int memoryCount = 2,
  }) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async =>
          fakeAlbum('Viaje', id: id, role: role, memoryCount: memoryCount);
    return SignedInApp.pump(
      tester,
      albums: albums,
      memories: memories,
      startAt: AppRoutes.albumMemories('a1'),
    );
  }

  setUp(() => memories = FakeMemoriesRepository());

  testWidgets('la tarjeta del álbum abre la página de recuerdos y vuelve', (
    tester,
  ) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, memoryCount: 2);
    final app = await SignedInApp.pump(
      tester,
      albums: albums,
      memories: memories,
      startAt: AppRoutes.album('a1'),
    );
    expect(find.text('FOTOS'), findsOneWidget);
    expect(find.text('Ver y generar recuerdos'), findsOneWidget);
    expect(memories.listCalls, isEmpty);

    await tester.tap(find.text('Recuerdos · 2'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.albumMemories('a1'));
    expect(find.text('RECUERDOS · 2'), findsOneWidget);
    expect(find.byType(MemoryCard), findsNWidgets(2));
    expect(find.text('Generar recuerdo'), findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.album('a1'));
  });

  testWidgets('el lector ve "Ver los recuerdos" y no puede generar', (
    tester,
  ) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async =>
          fakeAlbum('Viaje', id: id, role: AlbumRole.viewer, memoryCount: 2);
    await SignedInApp.pump(
      tester,
      albums: albums,
      memories: memories,
      startAt: AppRoutes.album('a1'),
    );
    expect(find.text('Ver los recuerdos'), findsOneWidget);

    await tester.tap(find.text('Recuerdos · 2'));
    await tester.pumpAndSettle();

    expect(find.text('Generar recuerdo'), findsNothing);
  });

  testWidgets('cada tarjeta dice formato, quién y cuándo', (tester) async {
    memories.onList = (_) async => MemoryPage(
      items: [
        fakeMemory('m1', by: 'ana.paz'),
        fakeMemory(
          'm2',
          title: 'Llegada a Cusco',
          type: MemoryType.collage,
          photoCount: 6,
        ),
        fakeMemory('m3', title: 'Sin dueño', by: null, pageCount: 1),
      ],
      nextCursor: null,
    );
    await openMemories(tester, memoryCount: 3);

    expect(find.text('Libro · 4 páginas'), findsOneWidget);
    expect(find.text('Tú · 22 oct 2026'), findsOneWidget);
    expect(find.text('Collage · 6 fotos'), findsOneWidget);
    expect(find.text('Ana Ríos · 22 oct 2026'), findsOneWidget);
    expect(find.text('Libro · 1 página'), findsOneWidget);
    expect(find.text('Una cuenta eliminada · 22 oct 2026'), findsOneWidget);
  });

  testWidgets('uno que se genera y uno que falló lo dicen sobre la imagen', (
    tester,
  ) async {
    memories.onList = (_) async => MemoryPage(
      items: [
        fakeMemory('m1', status: MemoryStatus.generating),
        fakeMemory('m2', status: MemoryStatus.failed),
      ],
      nextCursor: null,
    );
    memories.onGet = (id) async =>
        fakeMemory(id, status: MemoryStatus.generating);
    final app = await SignedInApp.pump(
      tester,
      albums: FakeAlbumsRepository()
        ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, memoryCount: 1),
      memories: memories,
      startAt: AppRoutes.albumMemories('a1'),
      // La tarjeta que se genera sigue preguntando: no se asienta.
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Generándose…'), findsOneWidget);
    expect(find.text('Libro · generándose'), findsOneWidget);
    expect(find.text('No se pudo generar'), findsOneWidget);

    // Al cerrar se deja de preguntar (P4): sin eso queda un Timer vivo.
    await tester.pumpWidget(const SizedBox());
    app.container.dispose();
  });

  for (final role in [AlbumRole.owner, AlbumRole.editor]) {
    testWidgets('${role.label}: "Generar recuerdo" abre el paso 1', (
      tester,
    ) async {
      final app = await openMemories(tester, role: role);

      await tester.tap(find.widgetWithText(FilledButton, 'Generar recuerdo'));
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.newMemory('a1'));
    });
  }

  testWidgets('el lector ve los recuerdos pero no "Generar recuerdo"', (
    tester,
  ) async {
    memories.onList = (_) async =>
        const MemoryPage(items: [], nextCursor: null);
    await openMemories(tester, role: AlbumRole.viewer, memoryCount: 0);

    expect(
      find.text('Todavía no hay recuerdos en este álbum.'),
      findsOneWidget,
    );
    expect(
      find.text('Elige fotos y textos y guarda el momento.'),
      findsNothing,
    );
    expect(find.text('Generar recuerdo'), findsNothing);
  });

  testWidgets('vacío para el dueño invita a generar', (tester) async {
    memories.onList = (_) async =>
        const MemoryPage(items: [], nextCursor: null);
    await openMemories(tester, memoryCount: 0);

    expect(find.text('RECUERDOS · 0'), findsOneWidget);
    expect(
      find.text('Elige fotos y textos y guarda el momento.'),
      findsOneWidget,
    );
  });

  testWidgets('si falla, "Reintentar" vuelve a pedir', (tester) async {
    var fail = true;
    memories.onList = (_) async => fail
        ? throw const ApiError(ApiErrorCode.network)
        : MemoryPage(items: [fakeMemory('m1')], nextCursor: null);
    await openMemories(tester);
    expect(find.text('No pudimos cargar los recuerdos.'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.byType(MemoryCard), findsOneWidget);
  });
}
