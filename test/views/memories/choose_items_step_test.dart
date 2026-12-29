import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/descriptions_repository.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/memories/choosable_tiles.dart';
import 'package:memories/views/memories/choose_items_step.dart';
import 'package:memories/views/memories/leave_memory_sheet.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../../view_models/albums/texts_fakes.dart';
import '../signed_in_app.dart';

void main() {
  late FakePhotosRepository photos;
  late FakeDescriptionsRepository texts;

  /// "Generar recuerdo" abierto sobre el álbum, con [textCount] textos
  /// sueltos.
  Future<SignedInApp> openGenerate(
    WidgetTester tester, {
    int textCount = 1,
  }) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async =>
          fakeAlbum('Viaje de promoción', id: id, textCount: textCount);
    final app = await SignedInApp.pump(
      tester,
      albums: albums,
      photos: photos,
      texts: texts,
      startAt: AppRoutes.album('a1', memories: true),
    );
    app.container.read(routerProvider).push(AppRoutes.newMemory('a1'));
    await tester.pumpAndSettle();
    return app;
  }

  Finder tile(String id) => find.byWidgetPredicate(
    (widget) => widget is ChoosablePhotoTile && widget.photo.id == id,
  );

  final next = find.widgetWithText(FilledButton, 'Siguiente');

  setUp(() {
    photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(
        items: [
          fakePhoto('f1', description: fakeText('d1', photoId: 'f1')),
          fakePhoto('f2'),
          fakePhoto('f3'),
        ],
        nextCursor: null,
      );
    texts = FakeDescriptionsRepository()
      ..onList = (_) async => DescriptionPage(
        items: [fakeText('t1', text: 'Nadie durmió la noche antes.')],
        nextCursor: null,
      );
  });

  testWidgets('paso 1: título, selector y "Siguiente" desactivado', (
    tester,
  ) async {
    await openGenerate(tester);

    expect(find.text('PASO 1 DE 2'), findsOneWidget);
    expect(find.text('Elige qué cuenta el momento'), findsOneWidget);
    expect(
      find.text('Del álbum Viaje de promoción. Hasta 10 fotos.'),
      findsOneWidget,
    );
    expect(find.text('Fotos · 3'), findsOneWidget);
    expect(find.text('Textos sueltos · 1'), findsOneWidget);
    expect(find.text('Tienes 1 texto suelto.'), findsOneWidget);
    expect(find.text('0 de 10 fotos · 0 textos sueltos'), findsOneWidget);
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
  });

  testWidgets('tocar fotos las numera y el aviso dice cuál trae texto', (
    tester,
  ) async {
    await openGenerate(tester);

    await tester.tap(tile('f2'));
    await tester.tap(tile('f1'));
    await tester.pump();

    expect(
      find.descendant(of: tile('f2'), matching: find.text('1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile('f1'), matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.text('Tienes 1 texto suelto. La foto 2 ya trae su descripción.'),
      findsOneWidget,
    );
    expect(find.text('2 de 10 fotos · 0 textos sueltos'), findsOneWidget);
    expect(tester.widget<FilledButton>(next).onPressed, isNotNull);
  });

  testWidgets('la pestaña de textos elige con la casilla', (tester) async {
    await openGenerate(tester);

    await tester.tap(find.text('Textos sueltos · 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ChoosableTextCard));
    await tester.pump();

    expect(find.text('“Nadie durmió la noche antes.”'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('0 de 10 fotos · 1 texto suelto'), findsOneWidget);
  });

  testWidgets('el aviso de textos lleva a su pestaña', (tester) async {
    await openGenerate(tester);

    await tester.tap(find.text('Tienes 1 texto suelto.'));
    await tester.pumpAndSettle();

    expect(find.byType(ChoosableTextCard), findsOneWidget);
  });

  testWidgets('sin textos sueltos no hay selector ni aviso', (tester) async {
    await openGenerate(tester, textCount: 0);

    expect(find.text('Fotos · 3'), findsNothing);
    expect(find.textContaining('Tienes'), findsNothing);
    expect(find.byType(ChoosablePhotoTile), findsNWidgets(3));
  });

  testWidgets('la foto 11 no entra y se avisa (RN-31)', (tester) async {
    photos.onPhotos = (_) async => PhotoPage(
      items: [for (var i = 0; i < 11; i++) fakePhoto('p$i')],
      nextCursor: null,
    );
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await openGenerate(tester, textCount: 0);

    for (var i = 0; i < 11; i++) {
      await tester.tap(tile('p$i'));
      await tester.pump();
    }

    expect(find.text('10 de 10 fotos · 0 textos sueltos'), findsOneWidget);
    expect(find.text(photoLimitMessage), findsOneWidget);
  });

  testWidgets('sin fotos ni textos lo dice', (tester) async {
    photos.onPhotos = (_) async => const PhotoPage(items: [], nextCursor: null);
    await openGenerate(tester, textCount: 0);

    expect(
      find.text('Este álbum todavía no tiene fotos ni textos.'),
      findsOneWidget,
    );
  });

  testWidgets('cerrar sin elegir sale directo', (tester) async {
    final app = await openGenerate(tester);

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();

    expect(app.location, '/albums/a1');
  });

  testWidgets('cerrar con algo elegido pregunta (P8)', (tester) async {
    final app = await openGenerate(tester);
    await tester.tap(tile('f2'));
    await tester.pump();

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byType(LeaveMemorySheet), findsOneWidget);

    await tester.tap(find.text('Seguir eligiendo'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.newMemory('a1'));

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Salir'));
    await tester.pumpAndSettle();
    expect(app.location, '/albums/a1');
  });
}
