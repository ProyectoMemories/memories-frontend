import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/views/albums/arrange_photos_view.dart';
import 'package:memories/views/albums/photo_grid.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../signed_in_app.dart';

void main() {
  late FakePhotosRepository photos;

  /// Abre el álbum y, encima, "Ordenar fotos", como desde la hoja.
  Future<SignedInApp> openArrange(
    WidgetTester tester, {
    AlbumRole role = AlbumRole.owner,
  }) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, role: role);
    final app = await SignedInApp.pump(tester, albums: albums, photos: photos);
    final router = app.container.read(routerProvider)
      ..go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    router.push(AppRoutes.arrangePhotos('a1'));
    await tester.pumpAndSettle();
    return app;
  }

  final save = find.widgetWithText(FilledButton, 'Guardar orden');

  Finder tile(String id) => find.byKey(ValueKey(id));

  String spoken(WidgetTester tester, String id) => tester
      .getSemantics(
        find.descendant(of: tile(id), matching: find.byType(Semantics)).first,
      )
      .label;

  bool saveEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(save).onPressed != null;

  setUp(() {
    photos = FakePhotosRepository()
      ..onPhotos = (cursor) async => switch (cursor) {
        null => PhotoPage(
          items: [fakePhoto('a'), fakePhoto('b')],
          nextCursor: 'c1',
        ),
        _ => PhotoPage(items: [fakePhoto('c')], nextCursor: null),
      };
  });

  testWidgets('carga todas las fotos; "Guardar orden" empieza desactivado', (
    tester,
  ) async {
    await openArrange(tester);

    expect(find.byType(ArrangePhotosView), findsOneWidget);
    expect(find.byType(PhotoThumbnail), findsNWidgets(3));
    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 1 de 3');
    expect(saveEnabled(tester), isFalse);
  });

  testWidgets('el aviso del álbum no tapa "Guardar orden"', (tester) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum('Viaje', id: id);
    final app = await SignedInApp.pump(tester, albums: albums, photos: photos);
    final router = app.container.read(routerProvider)
      ..go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
        .showSnackBar(
          const SnackBar(content: Text('Orden de las fotos cambiado.')),
        );
    await tester.pump();
    router.push(AppRoutes.arrangePhotos('a1'));
    await tester.pumpAndSettle();

    expect(find.text('Orden de las fotos cambiado.'), findsNothing);
  });

  testWidgets('arrastrar con el dedo: mantener, mover y soltar', (
    tester,
  ) async {
    await openArrange(tester);

    final gesture = await tester.startGesture(tester.getCenter(tile('a')));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveTo(tester.getCenter(tile('c')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 3 de 3');
    expect(saveEnabled(tester), isTrue);
  });

  testWidgets('con el dedo, deslizar sin mantener no arrastra', (tester) async {
    await openArrange(tester);

    final gesture = await tester.startGesture(tester.getCenter(tile('a')));
    await gesture.moveTo(tester.getCenter(tile('c')));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 1 de 3');
  });

  testWidgets('arrastrar con el mouse, sin esperar', (tester) async {
    await openArrange(tester);

    final gesture = await tester.startGesture(
      tester.getCenter(tile('c')),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(4, 0));
    await gesture.moveTo(tester.getCenter(tile('a')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(spoken(tester, 'c'), 'Foto del 12 de marzo de 2026, 1 de 3');
  });

  testWidgets('lector: "Mover después" y "Mover antes"; en el borde no está', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openArrange(tester);

    final node = tester.getSemantics(
      find.descendant(of: tile('a'), matching: find.byType(Semantics)).first,
    );
    int id(String label) => CustomSemanticsAction.getIdentifier(
      CustomSemanticsAction(label: label),
    );
    final actions = node.getSemanticsData().customSemanticsActionIds!;
    expect(actions, contains(id('Mover después')));
    expect(actions, isNot(contains(id('Mover antes'))));
    final action = id('Mover después');
    node.owner!.performAction(node.id, SemanticsAction.customAction, action);
    await tester.pumpAndSettle();

    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 2 de 3');
    semantics.dispose();
  });

  testWidgets('teclado: Ctrl + → con la foto enfocada', (tester) async {
    await openArrange(tester);

    Focus.of(
      tester.element(
        find.descendant(of: tile('a'), matching: find.byType(PhotoThumbnail)),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 2 de 3');
  });

  testWidgets('guardar manda el orden y vuelve al álbum con el aviso', (
    tester,
  ) async {
    await openArrange(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(tile('c')),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(4, 0));
    await gesture.moveTo(tester.getCenter(tile('a')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(photos.arrangements.single.$2, ['c', 'a', 'b']);
    expect(find.byType(ArrangePhotosView), findsNothing);
    expect(find.text('Orden guardado.'), findsOneWidget);
  });

  testWidgets('409: vuelve a cargar y dice que las fotos cambiaron', (
    tester,
  ) async {
    photos.onArrange = (_) async =>
        throw const ApiError(ApiErrorCode.photoOrderOutdated);
    await openArrange(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(tile('c')),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(4, 0));
    await gesture.moveTo(tester.getCenter(tile('a')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.byType(ArrangePhotosView), findsOneWidget);
    expect(
      find.text(
        'Las fotos del álbum cambiaron mientras ordenabas. '
        'Vuelve a intentarlo.',
      ),
      findsOneWidget,
    );
    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 1 de 3');
  });

  testWidgets('salir con cambios pide confirmar', (tester) async {
    await openArrange(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(tile('c')),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(4, 0));
    await gesture.moveTo(tester.getCenter(tile('a')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar los cambios?'), findsOneWidget);

    await tester.tap(find.text('Seguir ordenando'));
    await tester.pumpAndSettle();
    expect(find.byType(ArrangePhotosView), findsOneWidget);

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.byType(ArrangePhotosView), findsNothing);
    expect(photos.arrangements, isEmpty);
  });

  testWidgets('salir sin cambios no pregunta', (tester) async {
    await openArrange(tester);

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();

    expect(find.byType(ArrangePhotosView), findsNothing);
    expect(find.text('¿Descartar los cambios?'), findsNothing);
  });

  testWidgets('sin arrastrar: tocar una foto y "Mover después"', (
    tester,
  ) async {
    await openArrange(tester);
    expect(find.text('Mover después'), findsNothing);

    await tester.tap(tile('a'));
    await tester.pump();
    await tester.tap(find.text('Mover después'));
    await tester.pump();

    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 2 de 3');
    expect(saveEnabled(tester), isTrue);
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Mover antes'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('409 y la recarga falla: la ✕ sigue cerrando', (tester) async {
    photos.onArrange = (_) async =>
        throw const ApiError(ApiErrorCode.photoOrderOutdated);
    await openArrange(tester);
    await tester.tap(tile('a'));
    await tester.pump();
    await tester.tap(find.text('Mover después'));
    await tester.pump();
    photos.onPhotos = (_) async => throw const ApiError(ApiErrorCode.network);

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('No pudimos cargar las fotos.'), findsOneWidget);
    expect(find.bySemanticsLabel('Guardando el orden'), findsNothing);

    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byType(ArrangePhotosView), findsNothing);
  });
}
