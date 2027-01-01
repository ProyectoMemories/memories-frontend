import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/views/albums/photo_grid.dart';
import 'package:memories/views/albums/photo_view.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../signed_in_app.dart';

/// Ordenar arrastrando en la cuadrícula del álbum (A4e, HU-30, D104).
void main() {
  late FakePhotosRepository photos;

  Future<SignedInApp> openAlbum(
    WidgetTester tester, {
    AlbumRole role = AlbumRole.owner,
  }) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, role: role);
    final app = await SignedInApp.pump(tester, albums: albums, photos: photos);
    final router = app.container.read(routerProvider)..go(AppRoutes.home);
    await tester.pumpAndSettle();
    router.push(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    return app;
  }

  final save = find.widgetWithText(FilledButton, 'Guardar orden');
  final discard = find.widgetWithText(OutlinedButton, 'Descartar');
  const hint =
      'Arrastra una foto para cambiarla de lugar (en el teléfono, '
      'mantenla apretada primero).';

  Finder tile(String id) => find.byKey(ValueKey(id));

  String spoken(WidgetTester tester, String id) => tester
      .getSemantics(
        find.descendant(of: tile(id), matching: find.byType(Semantics)).first,
      )
      .label;

  /// Con el mouse, [from] se suelta sobre [to].
  Future<void> mouseDrag(WidgetTester tester, String from, String to) async {
    final gesture = await tester.startGesture(
      tester.getCenter(tile(from)),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(4, 0));
    await gesture.moveTo(tester.getCenter(tile(to)));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
  }

  setUp(() {
    photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(
        items: [fakePhoto('a'), fakePhoto('b'), fakePhoto('c')],
        nextCursor: null,
      );
  });

  for (final role in [AlbumRole.owner, AlbumRole.editor]) {
    testWidgets('${role.label}: arrastra con el mouse y guarda', (
      tester,
    ) async {
      await openAlbum(tester, role: role);
      expect(find.text(hint), findsOneWidget);
      expect(save, findsNothing);

      await mouseDrag(tester, 'c', 'a');

      expect(spoken(tester, 'c'), 'Foto del 12 de marzo de 2026, 1 de 3');
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(photos.arrangements.single.$1, 'a1');
      expect(photos.arrangements.single.$2, ['c', 'a', 'b']);
      expect(save, findsNothing);
      expect(find.text('Orden guardado.'), findsOneWidget);
    });
  }

  testWidgets('lector: ni arrastre ni texto de ayuda', (tester) async {
    await openAlbum(tester, role: AlbumRole.viewer);

    expect(find.text(hint), findsNothing);
    expect(find.byType(PhotoTile), findsNWidgets(3));
    expect(tile('a'), findsNothing);
  });

  testWidgets('con una sola foto no hay nada que ordenar', (tester) async {
    photos.onPhotos = (_) async =>
        PhotoPage(items: [fakePhoto('a')], nextCursor: null);
    await openAlbum(tester);

    expect(find.text(hint), findsNothing);
    expect(find.byType(PhotoTile), findsOneWidget);
  });

  testWidgets('con el dedo: mantener, mover y soltar', (tester) async {
    await openAlbum(tester);

    final gesture = await tester.startGesture(tester.getCenter(tile('a')));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveTo(tester.getCenter(tile('c')));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 3 de 3');
    expect(save, findsOneWidget);
  });

  testWidgets('un toque sin mover abre la foto', (tester) async {
    await openAlbum(tester);

    await tester.tap(tile('b'));
    await tester.pumpAndSettle();

    expect(find.byType(PhotoView), findsOneWidget);
  });

  testWidgets('teclado: una sola parada por foto y Enter la abre', (
    tester,
  ) async {
    await openAlbum(tester);
    final focus = Focus.of(
      tester.element(
        find.descendant(of: tile('a'), matching: find.byType(PhotoThumbnail)),
      ),
    )..requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final next = FocusManager.instance.primaryFocus!.context!;
    expect(
      find
          .ancestor(of: find.byWidget(next.widget), matching: tile('b'))
          .evaluate(),
      isNotEmpty,
    );
    expect(focus.hasFocus, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(PhotoView), findsOneWidget);
  });

  testWidgets('"Descartar" vuelve al orden guardado', (tester) async {
    await openAlbum(tester);
    await mouseDrag(tester, 'c', 'a');

    await tester.tap(discard);
    await tester.pumpAndSettle();

    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 1 de 3');
    expect(save, findsNothing);
    expect(photos.arrangements, isEmpty);
  });

  testWidgets('volver a dejarla donde estaba quita "Guardar orden"', (
    tester,
  ) async {
    // Con el selector "Contenido · Recuerdos" (memories M1), en 800 × 600 el
    // pie de "Guardar orden" tapa la segunda fila: se usa un alto de teléfono.
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await openAlbum(tester);
    await mouseDrag(tester, 'c', 'a');
    await mouseDrag(tester, 'c', 'b');

    expect(save, findsNothing);
  });

  testWidgets('lector: "Mover después"; en el borde no hay "Mover antes"', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openAlbum(tester);

    final node = tester.getSemantics(
      find.descendant(of: tile('a'), matching: find.byType(Semantics)).first,
    );
    int id(String label) => CustomSemanticsAction.getIdentifier(
      CustomSemanticsAction(label: label),
    );
    final actions = node.getSemanticsData().customSemanticsActionIds!;
    expect(actions, contains(id('Mover después')));
    expect(actions, isNot(contains(id('Mover antes'))));
    node.owner!.performAction(
      node.id,
      SemanticsAction.customAction,
      id('Mover después'),
    );
    await tester.pumpAndSettle();

    expect(spoken(tester, 'a'), 'Foto del 12 de marzo de 2026, 2 de 3');
    expect(save, findsOneWidget);
    semantics.dispose();
  });

  testWidgets('teclado: Ctrl + → con la foto enfocada', (tester) async {
    await openAlbum(tester);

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

  testWidgets('las fotos que faltaban cargar van al final al guardar', (
    tester,
  ) async {
    photos.onPhotos = (cursor) async => cursor == null
        ? PhotoPage(items: [fakePhoto('a'), fakePhoto('b')], nextCursor: 'c1')
        : PhotoPage(items: [fakePhoto('c')], nextCursor: null);
    await openAlbum(tester);

    await mouseDrag(tester, 'b', 'a');
    // Sin el total: solo el lugar.
    expect(spoken(tester, 'b'), 'Foto del 12 de marzo de 2026');
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(photos.arrangements.single.$2, ['b', 'a', 'c']);
  });

  testWidgets('409: dice que las fotos cambiaron y deja el orden nuevo', (
    tester,
  ) async {
    photos.onArrange = (_) async =>
        throw const ApiError(ApiErrorCode.photoOrderOutdated);
    await openAlbum(tester);
    await mouseDrag(tester, 'c', 'a');

    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Las fotos del álbum cambiaron mientras ordenabas. '
        'Vuelve a intentarlo.',
      ),
      findsOneWidget,
    );
    expect(spoken(tester, 'c'), 'Foto del 12 de marzo de 2026, 1 de 3');
    expect(save, findsOneWidget);
  });

  testWidgets('403: avisa y quita el orden nuevo', (tester) async {
    photos.onArrange = (_) async =>
        throw const ApiError(ApiErrorCode.albumPermissionDenied);
    await openAlbum(tester);
    await mouseDrag(tester, 'c', 'a');

    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(
      find.text('Ya no puedes ordenar las fotos de este álbum.'),
      findsOneWidget,
    );
    expect(save, findsNothing);
  });

  testWidgets('salir con cambios pide confirmar', (tester) async {
    final app = await openAlbum(tester);
    await mouseDrag(tester, 'c', 'a');

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar el orden nuevo?'), findsOneWidget);

    await tester.tap(find.text('Seguir ordenando'));
    await tester.pumpAndSettle();
    expect(save, findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Descartar'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.home);
    expect(photos.arrangements, isEmpty);
  });
}
