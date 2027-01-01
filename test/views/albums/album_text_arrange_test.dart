import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' hide Description;
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/photo_arrangement_view_model.dart';
import 'package:memories/view_models/albums/text_arrangement_view_model.dart';
import 'package:memories/views/albums/album_texts_section.dart';
import 'package:memories/views/albums/text_card.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../../view_models/albums/texts_fakes.dart';
import '../signed_in_app.dart';

/// Ordenar los textos sueltos arrastrando en el álbum (A5b, HU-48, RN-94,
/// Pt5 y Pt6).
void main() {
  late FakeDescriptionsRepository texts;
  late FakePhotosRepository photos;

  Future<SignedInApp> openAlbum(
    WidgetTester tester, {
    AlbumRole role = AlbumRole.owner,
    int textCount = 3,
  }) async {
    await tester.binding.setSurfaceSize(const Size(420, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async =>
          fakeAlbum('Viaje', id: id, role: role, textCount: textCount);
    final app = await SignedInApp.pump(
      tester,
      albums: albums,
      texts: texts,
      photos: photos,
    );
    final router = app.container.read(routerProvider)..go(AppRoutes.home);
    await tester.pumpAndSettle();
    router.push(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    // Los textos tienen su pestaña (M1c).
    await tester.tap(find.text('Textos'));
    await tester.pumpAndSettle();
    return app;
  }

  final save = find.widgetWithText(FilledButton, 'Guardar orden');
  final discard = find.widgetWithText(OutlinedButton, 'Descartar');
  final handle = find.byIcon(Icons.drag_indicator);

  List<String> shownTexts(WidgetTester tester) => [
    for (final card in tester.widgetList<TextCard>(find.byType(TextCard)))
      card.text.id,
  ];

  /// Arrastra la primera tarjeta hacia abajo con su agarradera: con el dedo
  /// la mantiene apretada antes; con el mouse, al momento.
  Future<void> dragFirstDown(
    WidgetTester tester, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
    Finder? from,
  }) async {
    final gesture = await tester.startGesture(
      tester.getCenter((from ?? handle).first),
      kind: kind,
    );
    if (kind == PointerDeviceKind.touch) {
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    }
    for (var step = 0; step < 12; step++) {
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  setUp(() {
    texts = FakeDescriptionsRepository()
      ..onList = (_) async => DescriptionPage(
        items: [fakeText('a'), fakeText('b'), fakeText('c')],
        nextCursor: null,
      );
    photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(
        items: [fakePhoto('f1'), fakePhoto('f2')],
        nextCursor: null,
      );
  });

  for (final role in [AlbumRole.owner, AlbumRole.editor]) {
    testWidgets('${role.label}: arrastra un texto y guarda', (tester) async {
      await openAlbum(tester, role: role);
      expect(find.text(arrangeTextsHint), findsOneWidget);
      expect(handle, findsNWidgets(3));

      await dragFirstDown(tester);
      expect(shownTexts(tester).first, isNot('a'));
      expect(save, findsOneWidget);

      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(texts.arrangements.single.$2, shownTexts(tester));
      // Solo cambiaron los textos: las fotos no se mandan.
      expect(photos.arrangements, isEmpty);
      expect(save, findsNothing);
      expect(find.text('Orden guardado.'), findsOneWidget);
    });
  }

  testWidgets('el pie es uno para Fotos y Textos: cambiar no pregunta', (
    tester,
  ) async {
    await openAlbum(tester);
    await dragFirstDown(tester);
    final moved = shownTexts(tester);

    await tester.tap(find.text('Fotos'));
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar el orden nuevo?'), findsNothing);
    expect(find.byType(TextCard), findsNothing);
    expect(save, findsOneWidget);

    await tester.tap(find.text('Textos'));
    await tester.pumpAndSettle();
    expect(shownTexts(tester), moved);
  });

  testWidgets('con el mouse se arrastra la tarjeta al momento', (tester) async {
    await openAlbum(tester);

    await dragFirstDown(
      tester,
      kind: PointerDeviceKind.mouse,
      from: find.byType(TextCard),
    );

    expect(shownTexts(tester).first, isNot('a'));
    expect(save, findsOneWidget);
  });

  testWidgets('con el dedo, arrastrar sin mantener no mueve nada', (
    tester,
  ) async {
    await openAlbum(tester);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(TextCard).first),
    );
    for (var step = 0; step < 12; step++) {
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(shownTexts(tester), ['a', 'b', 'c']);
    expect(save, findsNothing);
  });

  testWidgets('un clic con el mouse abre las opciones', (tester) async {
    await openAlbum(tester);

    await tester.tap(
      find.byType(TextCard).first,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(find.text('Corregir texto'), findsOneWidget);
  });

  testWidgets('lector: ni agarradera ni ayuda', (tester) async {
    await openAlbum(tester, role: AlbumRole.viewer);

    expect(find.byType(TextCard), findsNWidgets(3));
    expect(handle, findsNothing);
    expect(find.text(arrangeTextsHint), findsNothing);
  });

  testWidgets('con un solo texto no hay nada que ordenar', (tester) async {
    texts.onList = (_) async =>
        DescriptionPage(items: [fakeText('a')], nextCursor: null);
    await openAlbum(tester, textCount: 1);

    expect(handle, findsNothing);
    expect(find.text(arrangeTextsHint), findsNothing);
  });

  testWidgets('un toque sigue abriendo las opciones del texto', (tester) async {
    await openAlbum(tester);

    await tester.tap(find.byType(TextCard).first);
    await tester.pumpAndSettle();

    expect(find.text('Corregir texto'), findsOneWidget);
    expect(save, findsNothing);
  });

  testWidgets('teclado: Ctrl + ↓ con el texto enfocado', (tester) async {
    await openAlbum(tester);

    Focus.of(tester.element(find.byType(TextCard).first)).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(shownTexts(tester), ['b', 'a', 'c']);
    expect(save, findsOneWidget);
  });

  testWidgets('lector de pantalla: la lista da las acciones de mover', (
    tester,
  ) async {
    await openAlbum(tester);
    final rows = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.customSemanticsActions != null,
    );
    final first = tester.widgetList<Semantics>(rows).first;
    final moveDown = first.properties.customSemanticsActions!.entries
        .firstWhere((entry) => entry.key.label == 'Move down')
        .value;

    moveDown();
    await tester.pumpAndSettle();

    expect(shownTexts(tester), ['b', 'a', 'c']);
  });

  testWidgets('"Descartar" vuelve al orden guardado', (tester) async {
    await openAlbum(tester);
    await dragFirstDown(tester);

    await tester.tap(discard);
    await tester.pumpAndSettle();

    expect(shownTexts(tester), ['a', 'b', 'c']);
    expect(save, findsNothing);
  });

  testWidgets('409: dice que los textos cambiaron y deja el orden nuevo', (
    tester,
  ) async {
    texts.onArrange = (_) async =>
        throw const ApiError(ApiErrorCode.textOrderOutdated);
    await openAlbum(tester);
    await dragFirstDown(tester);
    final moved = shownTexts(tester);

    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text(textsChangedWhileArranging), findsOneWidget);
    expect(shownTexts(tester), moved);
    expect(save, findsOneWidget);
  });

  testWidgets('un solo pie: guarda las fotos y después los textos (Pt6)', (
    tester,
  ) async {
    final app = await openAlbum(tester);
    await dragFirstDown(tester);
    // Mueve también una foto, como lo haría la cuadrícula.
    app.container.read(photoArrangementProvider('a1').notifier).move(1, 0);
    await tester.pumpAndSettle();
    expect(save, findsOneWidget);

    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(photos.arrangements.single.$2, ['f2', 'f1']);
    expect(texts.arrangements, hasLength(1));
    // Un solo aviso al final.
    expect(find.text('Orden guardado.'), findsOneWidget);
  });

  testWidgets('si las fotos se guardan y los textos fallan, lo dice (Pt6)', (
    tester,
  ) async {
    texts.onArrange = (_) async => throw const ApiError(ApiErrorCode.network);
    final app = await openAlbum(tester);
    await dragFirstDown(tester);
    app.container.read(photoArrangementProvider('a1').notifier).move(1, 0);
    await tester.pumpAndSettle();

    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(photos.arrangements, hasLength(1));
    expect(find.textContaining(photosSavedTextsFailed), findsOneWidget);
    // Los textos siguen movidos para reintentar.
    expect(save, findsOneWidget);
  });

  testWidgets('salir con textos movidos pide confirmar', (tester) async {
    final app = await openAlbum(tester);
    await dragFirstDown(tester);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar el orden nuevo?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Descartar'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.home);
    expect(texts.arrangements, isEmpty);
  });
}
