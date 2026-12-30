import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/view_models/memories/memory_view_model.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/memories/memories_fakes.dart';
import '../signed_in_app.dart';

void main() {
  late FakeMemoriesRepository memories;

  /// El recuerdo m1 abierto sobre la pestaña Recuerdos del álbum a1.
  Future<SignedInApp> openMemory(
    WidgetTester tester, {
    bool settle = true,
  }) async {
    final app = await SignedInApp.pump(
      tester,
      albums: FakeAlbumsRepository()
        ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, memoryCount: 1),
      memories: memories,
      startAt: AppRoutes.albumMemories('a1'),
      settle: settle,
    );
    app.container.read(routerProvider).push(AppRoutes.memory('a1', 'm1'));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    return app;
  }

  /// Sin esto queda un Timer vivo de los que preguntan.
  Future<void> close(WidgetTester tester, SignedInApp app) async {
    await tester.pumpWidget(const SizedBox());
    app.container.dispose();
  }

  setUp(() => memories = FakeMemoriesRepository());

  testWidgets('se está armando: lo dice y al quedar listo cambia sola', (
    tester,
  ) async {
    var ready = false;
    memories.onList = (_) async => MemoryPage(
      items: [fakeMemory('m1', status: MemoryStatus.generating)],
      nextCursor: null,
    );
    memories.onGet = (id) async => fakeMemory(
      id,
      status: ready ? MemoryStatus.ready : MemoryStatus.generating,
    );
    final app = await openMemory(tester, settle: false);

    expect(find.text('Armando tu recuerdo'), findsOneWidget);
    expect(
      find.text(
        'Estamos uniendo las fotos y los textos en un libro. Puedes salir: '
        'lo encontrarás en la pestaña Recuerdos del álbum.',
      ),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    ready = true;
    await tester.pump(generatingMemoryPollInterval);
    await tester.pump();

    expect(find.text('Armando tu recuerdo'), findsNothing);
    await close(tester, app);
  });

  testWidgets('un collage dice "las fotos en un collage"', (tester) async {
    memories.onGet = (id) async => fakeMemory(
      id,
      type: MemoryType.collage,
      status: MemoryStatus.generating,
    );
    final app = await openMemory(tester, settle: false);

    expect(find.textContaining('las fotos en un collage'), findsOneWidget);
    await close(tester, app);
  });

  testWidgets('"Volver a los recuerdos" vuelve a su página', (tester) async {
    memories.onGet = (id) async =>
        fakeMemory(id, status: MemoryStatus.generating);
    final app = await openMemory(tester, settle: false);

    await tester.tap(find.text('Volver a los recuerdos'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(app.location, '/albums/a1/memories');
    expect(find.text('RECUERDOS · 1'), findsOneWidget);
    await close(tester, app);
  });

  testWidgets('si falló, lo dice', (tester) async {
    memories.onGet = (id) async => fakeMemory(id, status: MemoryStatus.failed);
    await openMemory(tester);

    expect(find.text('No pudimos armar este recuerdo.'), findsOneWidget);
    expect(
      find.text('Puede que una foto ya no esté en el álbum.'),
      findsOneWidget,
    );
    expect(find.text('Volver a los recuerdos'), findsOneWidget);
  });

  testWidgets('uno que ya no está: "ya no está disponible" (D60)', (
    tester,
  ) async {
    memories.onGet = (_) async => throw const ApiError(ApiErrorCode.notFound);
    final app = await openMemory(tester);

    expect(find.text('Este recuerdo ya no está disponible.'), findsOneWidget);
    await tester.tap(find.text('Volver a los recuerdos'));
    await tester.pumpAndSettle();
    expect(app.location, '/albums/a1/memories');
  });

  testWidgets('sin red: "Reintentar" vuelve a pedirlo', (tester) async {
    var fail = true;
    memories.onGet = (id) async => fail
        ? throw const ApiError(ApiErrorCode.network)
        : fakeMemory(id, status: MemoryStatus.failed);
    await openMemory(tester);
    expect(find.text('No pudimos cargar el recuerdo.'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('No pudimos armar este recuerdo.'), findsOneWidget);
  });
}
