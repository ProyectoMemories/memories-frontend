import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide Description;
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/descriptions_repository.dart';
import 'package:memories/views/albums/text_card.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/texts_fakes.dart';
import '../signed_in_app.dart';
import 'album_test_helpers.dart' show tapVisible;

void main() {
  /// Mi usuario en los tests (el perfil falso de Ana).
  const me = 'ana.paz';

  FakeDescriptionsRepository textsOf(List<Description> items) =>
      FakeDescriptionsRepository()
        ..onList = (_) async => DescriptionPage(items: items, nextCursor: null);

  Future<SignedInApp> openAlbum(
    WidgetTester tester, {
    AlbumRole role = AlbumRole.owner,
    int textCount = 2,
    FakeDescriptionsRepository? texts,
  }) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async =>
          fakeAlbum('Viaje', id: id, role: role, textCount: textCount);
    final app = await SignedInApp.pump(
      tester,
      albums: albums,
      texts:
          texts ??
          textsOf([
            fakeText('t2', by: me, text: 'Lo mío'),
            fakeText('t1', canChange: false, canDelete: false),
          ]),
    );
    app.container.read(routerProvider).go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    // Los textos tienen su pestaña (M1c).
    await tester.tap(find.text('Textos'));
    await tester.pumpAndSettle();
    return app;
  }

  Finder card(String id) => find.byWidgetPredicate(
    (widget) => widget is TextCard && widget.text.id == id,
  );

  for (final role in [AlbumRole.owner, AlbumRole.editor]) {
    testWidgets('${role.label}: "Escribir" abre la pantalla para escribir', (
      tester,
    ) async {
      final app = await openAlbum(tester, role: role);

      expect(find.text('Subir fotos'), findsOneWidget);
      await tapVisible(tester, find.text('Escribir'));

      expect(app.location, AppRoutes.newText('a1'));
    });
  }

  testWidgets('el lector ve los textos pero no "Escribir"', (tester) async {
    await openAlbum(
      tester,
      role: AlbumRole.viewer,
      texts: textsOf([fakeText('t1', canChange: false, canDelete: false)]),
      textCount: 1,
    );

    expect(find.text('Escribir'), findsNothing);
    expect(find.text('TEXTOS SUELTOS · 1'), findsOneWidget);
    expect(find.byType(TextCard), findsOneWidget);
  });

  testWidgets('las tarjetas: el texto entre comillas y quién lo escribió', (
    tester,
  ) async {
    await openAlbum(tester);

    expect(find.text('TEXTOS SUELTOS · 2'), findsOneWidget);
    expect(find.text('“Lo mío”'), findsOneWidget);
    expect(find.text('Escrito por ti · 27 dic 2026'), findsOneWidget);
    expect(find.text('Escrito por Ana Ríos · 27 dic 2026'), findsOneWidget);
    // Las fotos están en su pestaña (M1c).
    expect(find.text('FOTOS'), findsNothing);
  });

  testWidgets('la tarjeta que se toca se lee con quién la escribió', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openAlbum(tester);

    expect(
      tester.getSemantics(
        find.descendant(of: card('t2'), matching: find.byType(InkWell)),
      ),
      isSemantics(
        isButton: true,
        hasTapAction: true,
        hint: 'Opciones',
        label: '“Lo mío”\nEscrito por ti · 27 dic 2026',
      ),
    );
    handle.dispose();
  });

  testWidgets('una cuenta eliminada se dice así', (tester) async {
    await openAlbum(
      tester,
      texts: textsOf([fakeText('t1', by: null, canChange: false)]),
      textCount: 1,
    );

    expect(
      find.text('Escrito por una cuenta eliminada · 27 dic 2026'),
      findsOneWidget,
    );
  });

  testWidgets('sin textos sueltos lo dice y no se pide la lista', (
    tester,
  ) async {
    final texts = textsOf([]);
    await openAlbum(tester, textCount: 0, texts: texts);

    expect(find.text('TEXTOS SUELTOS · 0'), findsOneWidget);
    expect(find.text('Todavía no hay textos sueltos.'), findsOneWidget);
    expect(find.text('Escribe el primero con «Escribir».'), findsOneWidget);
    expect(texts.listCalls, isEmpty);
  });

  testWidgets('un texto que no puedo cambiar ni borrar no se toca', (
    tester,
  ) async {
    await openAlbum(tester);

    expect(
      find.descendant(of: card('t1'), matching: find.byIcon(Icons.more_horiz)),
      findsNothing,
    );
    expect(
      find.descendant(of: card('t2'), matching: find.byIcon(Icons.more_horiz)),
      findsOneWidget,
    );

    await tester.tap(card('t1'));
    await tester.pumpAndSettle();

    expect(find.text('Corregir texto'), findsNothing);
    expect(find.text('Borrar texto'), findsNothing);
  });

  testWidgets('mi texto: "Corregir texto" abre la pantalla para corregir', (
    tester,
  ) async {
    final app = await openAlbum(tester);

    await tapVisible(tester, card('t2'));
    expect(find.text('Borrar texto'), findsOneWidget);
    await tapVisible(tester, find.text('Corregir texto'));

    expect(app.location, AppRoutes.editText('a1', 't2'));
    expect(find.text('Corregir el texto'), findsOneWidget);
  });

  testWidgets('el dueño borra un texto ajeno; baja el conteo', (tester) async {
    final app = await openAlbum(
      tester,
      texts: textsOf([
        fakeText('t2', by: me),
        fakeText('t1', canChange: false),
      ]),
    );

    await tapVisible(tester, card('t1'));
    expect(find.text('Corregir texto'), findsNothing);
    await tapVisible(tester, find.text('Borrar texto'));
    expect(find.text('¿Borrar este texto?'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Borrar texto'));

    expect(app.texts.deleteCalls, [('a1', 't1')]);
    expect(card('t1'), findsNothing);
    expect(find.text('TEXTOS SUELTOS · 1'), findsOneWidget);
    expect(find.text('Texto borrado.'), findsOneWidget);
  });

  testWidgets('un texto largo se corta y "Ver todo" lo abre', (tester) async {
    final long = List.filled(80, 'Una línea más del viaje.').join(' ');
    await openAlbum(
      tester,
      texts: textsOf([fakeText('t1', text: long, canChange: false)]),
      textCount: 1,
    );

    final text = find.descendant(of: card('t1'), matching: find.byType(Text));
    expect(tester.widget<Text>(text.first).maxLines, TextCard.collapsedLines);

    await tapVisible(tester, find.text('Ver todo'));

    expect(tester.widget<Text>(text.first).maxLines, isNull);
    expect(find.text('Ver menos'), findsOneWidget);
  });
}
