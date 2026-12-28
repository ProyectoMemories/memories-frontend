import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide Description;
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/photos_fakes.dart';
import '../../view_models/albums/texts_fakes.dart';
import '../signed_in_app.dart';
import 'album_test_helpers.dart' show fieldLabeled, tapVisible;

void main() {
  /// Abre [route] encima del álbum, como al tocar "Escribir".
  Future<SignedInApp> open(
    WidgetTester tester,
    String route, {
    FakeDescriptionsRepository? texts,
    FakePhotosRepository? photos,
  }) async {
    final app = await SignedInApp.pump(tester, texts: texts, photos: photos);
    final router = app.container.read(routerProvider);
    router.go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    router.push(route);
    await tester.pumpAndSettle();
    return app;
  }

  bool saveEnabled(WidgetTester tester, String label) {
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text(label),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    return button.onPressed != null;
  }

  testWidgets('texto suelto: escribir, contar y guardar en el álbum', (
    tester,
  ) async {
    final app = await open(tester, AppRoutes.newText('a1'));

    expect(find.text('Un texto para el álbum'), findsOneWidget);
    expect(find.text('0 / 2000'), findsOneWidget);
    expect(saveEnabled(tester, 'Guardar en el álbum'), isFalse);

    await tester.enterText(fieldLabeled('Texto'), '  Fue el mejor viaje.  ');
    await tester.pump();
    expect(find.text('19 / 2000'), findsOneWidget);
    expect(saveEnabled(tester, 'Guardar en el álbum'), isTrue);

    await tapVisible(tester, find.text('Guardar en el álbum'));

    expect(app.texts.writeCalls, [('a1', 'Fue el mejor viaje.')]);
    expect(app.location, AppRoutes.album('a1'));
    expect(find.text('Texto guardado en el álbum.'), findsOneWidget);
  });

  testWidgets('el contador se lee en palabras', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, AppRoutes.newText('a1'));

    await tester.enterText(fieldLabeled('Texto'), 'Hola');
    await tester.pump();

    expect(
      tester.getSemantics(fieldLabeled('Texto')).label,
      'Texto\n4 de 2000 caracteres',
    );
    handle.dispose();
  });

  testWidgets('salir con algo escrito pregunta antes', (tester) async {
    final app = await open(tester, AppRoutes.newText('a1'));
    await tester.enterText(fieldLabeled('Texto'), 'Algo');
    await tester.pump();

    await tapVisible(tester, find.byTooltip('Cerrar'));
    expect(find.text('¿Dejar el texto sin guardar?'), findsOneWidget);

    await tapVisible(tester, find.text('Seguir escribiendo'));
    expect(app.location, AppRoutes.newText('a1'));

    await tapVisible(tester, find.byTooltip('Cerrar'));
    await tapVisible(tester, find.text('Salir sin guardar'));
    expect(app.location, AppRoutes.album('a1'));
    expect(app.texts.writeCalls, isEmpty);
  });

  testWidgets('salir sin escribir no pregunta', (tester) async {
    final app = await open(tester, AppRoutes.newText('a1'));

    await tapVisible(tester, find.byTooltip('Cerrar'));

    expect(find.text('¿Dejar el texto sin guardar?'), findsNothing);
    expect(app.location, AppRoutes.album('a1'));
  });

  testWidgets('el error del texto va bajo el campo', (tester) async {
    final texts = FakeDescriptionsRepository()
      ..onList = ((_) async =>
          const DescriptionPage(items: [], nextCursor: null))
      ..onWrite = (_) async =>
          throw const ApiError(ApiErrorCode.invalidDescription);
    await open(tester, AppRoutes.newText('a1'), texts: texts);
    await tester.enterText(fieldLabeled('Texto'), 'Algo');
    await tester.pump();

    await tapVisible(tester, find.text('Guardar en el álbum'));

    expect(
      find.text('Escribe un texto de hasta 2000 caracteres.'),
      findsOneWidget,
    );
  });

  testWidgets('corregir trae el texto y guarda con "Guardar cambios"', (
    tester,
  ) async {
    final texts = FakeDescriptionsRepository()
      ..onList = (_) async => DescriptionPage(
        items: [fakeText('t1', text: 'Hola')],
        nextCursor: null,
      );
    final app = await open(
      tester,
      AppRoutes.editText('a1', 't1'),
      texts: texts,
    );

    expect(find.text('Corregir el texto'), findsOneWidget);
    expect(find.text('Hola'), findsOneWidget);
    expect(saveEnabled(tester, 'Guardar cambios'), isFalse);

    await tester.enterText(fieldLabeled('Texto'), 'Hola de nuevo');
    await tester.pump();
    await tapVisible(tester, find.text('Guardar cambios'));

    expect(app.texts.changeCalls, [('a1', 't1', 'Hola de nuevo')]);
    expect(find.text('Texto corregido.'), findsOneWidget);
  });

  testWidgets('corregir un texto que no está en la lista vuelve al álbum', (
    tester,
  ) async {
    final app = await open(tester, AppRoutes.editText('a1', 'otro'));

    expect(app.location, AppRoutes.album('a1'));
  });

  testWidgets('el texto de una foto: su título, su miniatura y su botón', (
    tester,
  ) async {
    final photos = FakePhotosRepository()
      ..onPhotos = (_) async =>
          PhotoPage(items: [fakePhoto('f1')], nextCursor: null);
    final app = await open(
      tester,
      AppRoutes.photoText('a1', 'f1'),
      photos: photos,
    );

    expect(find.text('Un texto para esta foto'), findsOneWidget);
    expect(find.bySemanticsLabel('Foto a la que le escribes'), findsOneWidget);

    await tester.enterText(fieldLabeled('Texto'), 'Ahí');
    await tester.pump();
    await tapVisible(tester, find.text('Guardar en la foto'));

    expect(app.texts.setOnPhotoCalls, [('a1', 'f1', 'Ahí')]);
  });
}
