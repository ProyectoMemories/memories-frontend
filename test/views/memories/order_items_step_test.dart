import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/memories/memory_draft_view_model.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/memories/choosable_tiles.dart';
import 'package:memories/views/memories/order_items_step.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../../view_models/albums/texts_fakes.dart';
import '../../view_models/memories/memories_fakes.dart';
import '../signed_in_app.dart';

void main() {
  late FakeMemoriesRepository memories;

  /// El paso 2 con la foto f1 (con texto), la f2 y, si [withLoose], el
  /// texto suelto t1, en ese orden.
  Future<SignedInApp> openOrder(
    WidgetTester tester, {
    bool withLoose = true,
  }) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(
        items: [
          fakePhoto(
            'f1',
            description: fakeText(
              'd1',
              photoId: 'f1',
              text: 'Llegamos justo para el amanecer.',
            ),
          ),
          fakePhoto('f2'),
        ],
        nextCursor: null,
      );
    final texts = FakeDescriptionsRepository()
      ..onList = (_) async => DescriptionPage(
        items: [fakeText('t1', text: 'Fue la primera vez.')],
        nextCursor: null,
      );
    final app = await SignedInApp.pump(
      tester,
      albums: FakeAlbumsRepository()
        ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, textCount: 1),
      photos: photos,
      texts: texts,
      memories: memories,
      startAt: AppRoutes.album('a1', memories: true),
    );
    app.container.read(routerProvider).push(AppRoutes.newMemory('a1'));
    await tester.pumpAndSettle();
    for (final id in ['f1', 'f2']) {
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is ChoosablePhotoTile && widget.photo.id == id,
        ),
      );
    }
    if (withLoose) {
      await tester.tap(find.text('Textos sueltos · 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ChoosableTextCard));
    }
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Siguiente'));
    await tester.pumpAndSettle();
    return app;
  }

  final generate = find.widgetWithText(FilledButton, 'Generar recuerdo');

  List<String> order(SignedInApp app) => [
    for (final entry in app.container.read(memoryDraftProvider('a1')).entries)
      entry.id,
  ];

  setUp(() => memories = FakeMemoriesRepository());

  testWidgets('paso 2: filas en el orden elegido y pie de libro', (
    tester,
  ) async {
    await openOrder(tester);

    expect(find.text('PASO 2 DE 2'), findsOneWidget);
    expect(find.text('Ordénalo y ponle título'), findsOneWidget);
    expect(find.text('Foto con texto'), findsOneWidget);
    expect(find.text('“Llegamos justo para el amanecer.”'), findsOneWidget);
    expect(find.text('Sin texto'), findsOneWidget);
    expect(find.text('FOTOS · 2'), findsOneWidget);
    expect(find.text('TEXTOS SUELTOS · 1'), findsOneWidget);
    expect(find.text('Texto suelto · va con la foto 1'), findsOneWidget);
    expect(
      find.text('Tiene textos: se generará como libro, de al menos 2 páginas'),
      findsOneWidget,
    );
    // Los textos se reparten entre las fotos (RN-95).
    expect(find.text(textsJoinPhotosHint), findsOneWidget);
    expect(
      find.text('Un recuerdo no se puede editar después.'),
      findsOneWidget,
    );
    // Sin título no se puede generar.
    expect(tester.widget<FilledButton>(generate).onPressed, isNull);
  });

  testWidgets('"Quitar texto" lo vuelve collage y "Poner texto" lo devuelve', (
    tester,
  ) async {
    await openOrder(tester, withLoose: false);
    // Sin textos sueltos no hay su lista ni hace falta decir con qué foto van.
    expect(find.text(textsJoinPhotosHint), findsNothing);
    expect(find.textContaining('TEXTOS SUELTOS'), findsNothing);

    await tester.tap(find.text('Quitar texto'));
    await tester.pump();
    expect(find.text('Solo fotos: se generará como collage'), findsOneWidget);

    await tester.tap(find.text('Poner texto'));
    await tester.pump();
    expect(find.textContaining('libro'), findsOneWidget);
  });

  testWidgets('el lector de pantalla puede mover cada fila', (tester) async {
    final app = await openOrder(tester);
    // Las acciones que la lista da a cada fila, de arriba abajo. En la prueba
    // salen en inglés; en la app, en español.
    List<Map<String, VoidCallback>> actions() => [
      for (final widget in tester.widgetList<Semantics>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.customSemanticsActions != null,
        ),
      ))
        {
          for (final MapEntry(:key, :value)
              in widget.properties.customSemanticsActions!.entries)
            key.label!: value,
        },
    ];

    // Dos fotos en su lista; el único texto, solo en la suya, no se mueve.
    expect([for (final row in actions()) row.length], [2, 2, 0]);

    actions()[1]['Move up']!();
    await tester.pump();
    expect(order(app), ['f2', 'f1', 't1']);
  });

  testWidgets('arrastrar con el asa mueve la fila', (tester) async {
    final app = await openOrder(tester);
    final handle = find.byIcon(Icons.drag_indicator);

    final gesture = await tester.startGesture(tester.getCenter(handle.first));
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(order(app).first, isNot('f1'));
  });

  testWidgets('con título genera y abre el recuerdo en su lugar', (
    tester,
  ) async {
    final app = await openOrder(tester);

    await tester.enterText(find.byType(TextField), '  Cusco ');
    await tester.pump();
    await tester.tap(generate);
    await tester.pumpAndSettle();

    final (_, title, items) = memories.generateCalls.single;
    expect(title, 'Cusco');
    expect(items, hasLength(3));
    expect(app.location, AppRoutes.memory('a1', 'nuevo'));

    // La pestaña de abajo pregunta por el nuevo: sin cerrar, queda un Timer.
    await tester.pumpWidget(const SizedBox());
    app.container.dispose();
  });

  testWidgets('un error se ve sobre el botón y se queda en el paso 2', (
    tester,
  ) async {
    memories.onGenerate = (_, _) async =>
        throw const ApiError(ApiErrorCode.tooManyMemories);
    final app = await openOrder(tester);

    await tester.enterText(find.byType(TextField), 'Cusco');
    await tester.pump();
    await tester.tap(generate);
    await tester.pumpAndSettle();

    expect(find.text(tooManyMemoriesMessage), findsOneWidget);
    expect(app.location, AppRoutes.newMemory('a1'));
  });

  testWidgets('volver lleva al paso 1 sin perder el título ni lo elegido', (
    tester,
  ) async {
    final app = await openOrder(tester);
    await tester.enterText(find.byType(TextField), 'Cusco');

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('PASO 1 DE 2'), findsOneWidget);
    expect(app.container.read(memoryDraftProvider('a1')).entries, hasLength(3));

    await tester.tap(find.widgetWithText(FilledButton, 'Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('Cusco'), findsOneWidget);
    expect(memories.generateCalls, isEmpty);
  });
}
