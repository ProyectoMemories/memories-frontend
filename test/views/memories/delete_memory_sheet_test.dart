import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/memories/memories_fakes.dart';
import '../signed_in_app.dart';

void main() {
  late FakeMemoriesRepository memories;

  Future<SignedInApp> openMemory(WidgetTester tester) async {
    final app = await SignedInApp.pump(
      tester,
      albums: FakeAlbumsRepository()
        ..onAlbum = (id) async => fakeAlbum(
          'Viaje',
          id: id,
          memoryCount: 2 - memories.deleteCalls.length,
        ),
      memories: memories,
      startAt: AppRoutes.albumMemories('a1'),
    );
    app.container.read(routerProvider).push(AppRoutes.memory('a1', 'm1'));
    await pumpFrames(tester);
    return app;
  }

  setUp(() {
    memories = FakeMemoriesRepository();
    imageCache.clear();
  });

  testWidgets('confirmar lo elimina y vuelve a los recuerdos con el aviso', (
    tester,
  ) async {
    final app = await openMemory(tester);

    await tester.tap(find.text('Eliminar'));
    await pumpFrames(tester);
    expect(find.text('¿Eliminar "Amanecer en Machu Picchu"?'), findsOneWidget);
    expect(
      find.textContaining('Las fotos y los textos siguen en el álbum.'),
      findsOneWidget,
    );
    expect(find.textContaining('No se puede deshacer.'), findsOneWidget);

    await tester.tap(find.text('Eliminar recuerdo'));
    await pumpFrames(tester);

    expect(memories.deleteCalls, [('a1', 'm1')]);
    expect(app.location, '/albums/a1/memories');
    expect(find.text('RECUERDOS · 1'), findsOneWidget);
    expect(find.text('Recuerdo eliminado.'), findsOneWidget);
  });

  testWidgets('"Cancelar" no elimina nada', (tester) async {
    final app = await openMemory(tester);

    await tester.tap(find.text('Eliminar'));
    await pumpFrames(tester);
    await tester.tap(find.text('Cancelar'));
    await pumpFrames(tester);

    expect(memories.deleteCalls, isEmpty);
    expect(app.location, '/albums/a1/memories/m1');
  });

  testWidgets('sin permiso no se ve "Eliminar" (RN-33)', (tester) async {
    memories.onGet = (id) async => fakeMemory(id, canDelete: false);
    await openMemory(tester);

    expect(find.text('Descargar'), findsOneWidget);
    expect(find.text('Eliminar'), findsNothing);
  });

  testWidgets('si perdió el permiso (403), lo dice en la hoja', (tester) async {
    memories.onDelete = (_) async =>
        throw const ApiError(ApiErrorCode.albumPermissionDenied);
    await openMemory(tester);

    await tester.tap(find.text('Eliminar'));
    await pumpFrames(tester);
    await tester.tap(find.text('Eliminar recuerdo'));
    await pumpFrames(tester);

    expect(find.text('Ya no puedes eliminar este recuerdo.'), findsOneWidget);
  });

  testWidgets('uno que falló también se puede eliminar', (tester) async {
    memories.onGet = (id) async => fakeMemory(id, status: MemoryStatus.failed);
    final app = await openMemory(tester);

    await tester.tap(find.text('Eliminar recuerdo'));
    await pumpFrames(tester);
    await tester.tap(find.text('Eliminar recuerdo').last);
    await pumpFrames(tester);

    expect(memories.deleteCalls, [('a1', 'm1')]);
    expect(app.location, '/albums/a1/memories');
  });
}

/// Las páginas giran mientras cargan: `pumpAndSettle` no terminaría.
Future<void> pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
