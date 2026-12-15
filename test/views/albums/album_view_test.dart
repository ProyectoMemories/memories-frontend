import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/views/albums/album_card.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../signed_in_app.dart';
import 'album_test_helpers.dart';

void main() {
  final viaje = fakeAlbum(
    'Viaje de promoción',
    id: 'a1',
    description: 'Fue la primera vez que viajamos solos.',
    dates: AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
  );

  /// Inicio con [album] y el álbum abierto encima.
  Future<SignedInApp> openAlbum(
    WidgetTester tester, {
    Album? album,
    FakeAlbumsRepository? albums,
  }) async {
    final shown = album ?? viaje;
    final repository = (albums ?? FakeAlbumsRepository())
      ..onList = (_) async => AlbumPage(items: [shown], nextCursor: null);
    repository.onAlbum = (_) async => shown;
    final app = await SignedInApp.pump(tester, albums: repository);
    await tester.tap(find.byType(AlbumCard));
    await tester.pumpAndSettle();
    return app;
  }

  testWidgets('muestra categoría, nombre, rol, fecha y descripción', (
    tester,
  ) async {
    await openAlbum(tester);

    expect(find.text('Viajes'), findsOneWidget);
    expect(find.text('Viaje de promoción'), findsOneWidget);
    expect(find.text('Eres dueño · 12–16 mar 2026'), findsOneWidget);
    expect(find.text('Fue la primera vez que viajamos solos.'), findsOneWidget);
    expect(find.text('Pronto podrás subir fotos aquí.'), findsOneWidget);
    expect(find.byTooltip('Más opciones del álbum'), findsOneWidget);
  });

  testWidgets('el lector no ve las opciones', (tester) async {
    await openAlbum(
      tester,
      album: fakeAlbum('Los del cole', id: 'a2', role: AlbumRole.viewer),
    );

    expect(find.text('Eres lector'), findsOneWidget);
    expect(find.byTooltip('Más opciones del álbum'), findsNothing);
  });

  for (final role in AlbumRole.values) {
    testWidgets('el ícono de miembros abre "Miembros" (${role.label})', (
      tester,
    ) async {
      // P1 de A3b: los tres roles llegan a la lista.
      final app = await openAlbum(
        tester,
        album: fakeAlbum('Viaje a Cusco', id: 'a3', role: role),
      );

      await tester.tap(find.byTooltip('Miembros del álbum'));
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.albumMembers('a3'));
    });
  }

  testWidgets('un álbum ajeno o borrado: "ya no está disponible"', (
    tester,
  ) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (_) async => throw const ApiError(ApiErrorCode.notFound);
    final app = await SignedInApp.pump(tester, albums: albums);
    app.container.read(routerProvider).go(AppRoutes.album('ajeno'));
    await tester.pumpAndSettle();

    expect(find.text('Este álbum ya no está disponible.'), findsOneWidget);
    await tester.tap(find.text('Volver a Inicio'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.home);
  });

  testWidgets('sin conexión: "Reintentar" vuelve a pedir', (tester) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (_) async => throw const ApiError(ApiErrorCode.network);
    final app = await SignedInApp.pump(tester, albums: albums);
    app.container.read(routerProvider).go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();

    expect(find.text('No pudimos cargar el álbum.'), findsOneWidget);
    albums.onAlbum = (_) async => viaje;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Viaje de promoción'), findsOneWidget);
  });

  testWidgets('volver regresa a Inicio', (tester) async {
    final app = await openAlbum(tester);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.home);
  });

  group('opciones', () {
    Future<SignedInApp> openOptions(
      WidgetTester tester, {
      FakeAlbumsRepository? albums,
    }) async {
      final app = await openAlbum(tester, albums: albums);
      await tester.tap(find.byTooltip('Más opciones del álbum'));
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('"Editar álbum" abre el formulario', (tester) async {
      final app = await openOptions(tester);

      expect(find.text('Nombre, categoría, fecha y descripción'), findsOne);
      await tester.tap(find.text('Editar álbum'));
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.editAlbum('a1'));
    });

    testWidgets('borrar: el botón espera al nombre; borra y va a Inicio', (
      tester,
    ) async {
      final albums = FakeAlbumsRepository();
      final app = await openOptions(tester, albums: albums);
      await tester.tap(find.text('Borrar álbum'));
      await tester.pumpAndSettle();

      expect(find.text('¿Borrar “Viaje de promoción”?'), findsOneWidget);
      final button = find.widgetWithText(FilledButton, 'Borrar álbum');
      expect(tester.widget<FilledButton>(button).onPressed, isNull);

      albums.onList = (_) async => const AlbumPage(items: [], nextCursor: null);
      await tester.enterText(
        fieldLabeled('Escribe el nombre del álbum para confirmar'),
        ' viaje de PROMOCIÓN',
      );
      await tester.pump();
      await tapVisible(tester, button);

      expect(albums.deletes, ['a1']);
      expect(app.location, AppRoutes.home);
      expect(find.text('Álbum borrado'), findsOneWidget);
      expect(find.text('Todavía no tienes álbumes.'), findsOneWidget);
    });

    testWidgets('si falla, la hoja sigue con el mensaje', (tester) async {
      final albums = FakeAlbumsRepository()
        ..onDelete = (_) async => throw const ApiError(ApiErrorCode.unknown);
      final app = await openOptions(tester, albums: albums);
      await tester.tap(find.text('Borrar álbum'));
      await tester.pumpAndSettle();

      await tester.enterText(
        fieldLabeled('Escribe el nombre del álbum para confirmar'),
        'Viaje de promoción',
      );
      await tester.pump();
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Borrar álbum'),
      );

      expect(
        find.text('No pudimos borrar el álbum. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      expect(app.location, AppRoutes.album('a1'));
    });

    testWidgets('mientras borra, la hoja no se cierra', (tester) async {
      final slow = Completer<void>();
      final albums = FakeAlbumsRepository()..onDelete = (_) => slow.future;
      await openOptions(tester, albums: albums);
      await tester.tap(find.text('Borrar álbum'));
      await tester.pumpAndSettle();
      await tester.enterText(
        fieldLabeled('Escribe el nombre del álbum para confirmar'),
        'Viaje de promoción',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Borrar álbum'));
      await tester.pump();

      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      expect(find.text('¿Borrar “Viaje de promoción”?'), findsOneWidget);
      slow.complete();
      await tester.pumpAndSettle();
    });
  });

  group('etiquetas', () {
    testWidgets('se ven como #nombre y se leen juntas', (tester) async {
      final semantics = tester.ensureSemantics();
      await openAlbum(
        tester,
        album: fakeAlbum(
          'Viaje',
          id: 'a1',
          tags: const [
            AlbumTag('cusco', removable: true),
            AlbumTag('promo2026', removable: false),
          ],
        ),
      );

      expect(find.text('#cusco'), findsOneWidget);
      expect(find.text('#promo2026'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Etiquetas: cusco, promo2026'),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Agregar etiqueta')),
        matchesSemantics(
          label: 'Agregar etiqueta',
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('varias etiquetas comparten línea, bajo la categoría', (
      tester,
    ) async {
      await openAlbum(
        tester,
        album: fakeAlbum(
          'Viaje',
          id: 'a1',
          tags: const [
            AlbumTag('cusco', removable: true),
            AlbumTag('yupi', removable: true),
          ],
        ),
      );

      final category = tester.getRect(find.text('Viajes'));
      final cusco = tester.getRect(find.text('#cusco'));
      final yupi = tester.getRect(find.text('#yupi'));
      final add = tester.getRect(find.text('Etiqueta'));
      expect(cusco.center.dy, moreOrLessEquals(yupi.center.dy, epsilon: 1));
      expect(cusco.right, lessThan(yupi.left));
      expect(category.bottom, lessThan(cusco.top));
      expect(cusco.bottom, lessThan(add.top));
    });

    testWidgets('el dueño ve "+ Etiqueta" y abre la hoja', (tester) async {
      await openAlbum(tester);

      await tester.tap(find.text('Etiqueta'));
      await tester.pumpAndSettle();

      expect(fieldLabeled('Nueva etiqueta'), findsOneWidget);
      expect(find.text('Todavía no tiene etiquetas.'), findsOneWidget);
    });

    testWidgets('el editor también la ve', (tester) async {
      await openAlbum(
        tester,
        album: fakeAlbum('Cole', id: 'a2', role: AlbumRole.editor),
      );
      expect(find.text('Etiqueta'), findsOneWidget);
    });

    testWidgets('el lector no ve "+ Etiqueta"', (tester) async {
      await openAlbum(
        tester,
        album: fakeAlbum('Cole', id: 'a2', role: AlbumRole.viewer),
      );
      expect(find.text('Etiqueta'), findsNothing);
    });

    testWidgets('lo que se agrega en la hoja aparece en el álbum', (
      tester,
    ) async {
      final albums = FakeAlbumsRepository();
      await openAlbum(tester, albums: albums);

      await tester.tap(find.text('Etiqueta'));
      await tester.pumpAndSettle();
      await tester.enterText(fieldLabeled('Nueva etiqueta'), 'Cusco');
      await tapVisible(tester, find.text('Agregar'));
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('#cusco'), findsOneWidget);
      expect(albums.albumCalls, ['a1']);
    });
  });
}
