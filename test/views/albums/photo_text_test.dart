import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide Description;
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/views/albums/photo_text_quote.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../../view_models/albums/texts_fakes.dart';
import '../signed_in_app.dart';
import 'album_test_helpers.dart' show tapVisible;

void main() {
  /// Mi usuario en los tests (el perfil falso de Ana).
  const me = 'ana.paz';

  /// Abre "Foto" de [photo] en un álbum donde tengo [role].
  Future<SignedInApp> openPhoto(
    WidgetTester tester,
    Photo photo, {
    AlbumRole role = AlbumRole.owner,
  }) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, role: role);
    final photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(items: [photo], nextCursor: null);
    final app = await SignedInApp.pump(tester, albums: albums, photos: photos);
    final router = app.container.read(routerProvider);
    router.go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    router.push(AppRoutes.albumPhoto('a1', photo.id));
    await tester.pumpAndSettle();
    return app;
  }

  Finder button(String label) => find.widgetWithText(OutlinedButton, label);

  testWidgets('el texto va entre comillas con quién lo escribió', (
    tester,
  ) async {
    await openPhoto(
      tester,
      fakePhoto(
        'f1',
        description: fakeText('d1', text: 'Ahí', photoId: 'f1'),
      ),
    );

    expect(find.byType(PhotoTextQuote), findsOneWidget);
    expect(find.text('“Ahí”'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PhotoTextQuote),
        matching: find.text('Escrito por Ana Ríos'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('mi foto sin texto: "Escribir un texto" abre la pantalla', (
    tester,
  ) async {
    final app = await openPhoto(
      tester,
      fakePhoto('f1', by: me),
      role: AlbumRole.editor,
    );

    expect(find.byType(PhotoTextQuote), findsNothing);
    await tapVisible(tester, button('Escribir un texto'));

    expect(app.location, AppRoutes.photoText('a1', 'f1'));
    expect(find.text('Un texto para esta foto'), findsOneWidget);
  });

  testWidgets('editor: en la foto de otra persona no escribe (RN-91)', (
    tester,
  ) async {
    await openPhoto(tester, fakePhoto('f1'), role: AlbumRole.editor);

    expect(button('Escribir un texto'), findsNothing);
  });

  testWidgets('lector: ve el texto, sin botones del texto', (tester) async {
    await openPhoto(
      tester,
      fakePhoto(
        'f1',
        description: fakeText(
          'd1',
          photoId: 'f1',
          canChange: false,
          canDelete: false,
        ),
      ),
      role: AlbumRole.viewer,
    );

    expect(find.byType(PhotoTextQuote), findsOneWidget);
    expect(button('Corregir texto'), findsNothing);
    expect(button('Borrar texto'), findsNothing);
    expect(button('Escribir un texto'), findsNothing);
  });

  testWidgets('mi texto: "Corregir texto" y "Borrar texto"', (tester) async {
    await openPhoto(
      tester,
      fakePhoto(
        'f1',
        by: me,
        description: fakeText('d1', by: me),
      ),
      role: AlbumRole.editor,
    );

    expect(find.text('Escrito por ti'), findsOneWidget);
    expect(button('Corregir texto'), findsOneWidget);
    expect(button('Borrar texto'), findsOneWidget);
  });

  testWidgets('el dueño ve "Reemplazar texto" en el texto de otra persona', (
    tester,
  ) async {
    await openPhoto(tester, fakePhoto('f1', description: fakeText('d1')));

    expect(button('Reemplazar texto'), findsOneWidget);
    expect(button('Corregir texto'), findsNothing);
  });

  testWidgets('editor que subió la foto: "Reemplazar" en el texto del dueño', (
    tester,
  ) async {
    await openPhoto(
      tester,
      fakePhoto(
        'f1',
        by: me,
        description: fakeText('d1', by: 'dueno'),
      ),
      role: AlbumRole.editor,
    );

    expect(button('Reemplazar texto'), findsOneWidget);
    expect(button('Corregir texto'), findsNothing);
  });

  testWidgets('texto de una cuenta eliminada: "Reemplazar texto"', (
    tester,
  ) async {
    await openPhoto(
      tester,
      fakePhoto('f1', description: fakeText('d1', by: null)),
    );

    expect(button('Reemplazar texto'), findsOneWidget);
  });

  testWidgets('borrar el texto: confirma, lo quita y avisa', (tester) async {
    final app = await openPhoto(
      tester,
      fakePhoto(
        'f1',
        by: me,
        description: fakeText('d1', by: me),
      ),
    );

    await tapVisible(tester, button('Borrar texto'));
    expect(find.text('¿Borrar este texto?'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Borrar texto'));

    expect(app.texts.deleteCalls, [('a1', 'd1')]);
    expect(find.byType(PhotoTextQuote), findsNothing);
    expect(find.text('Texto borrado.'), findsOneWidget);
    expect(button('Escribir un texto'), findsOneWidget);
  });
}
