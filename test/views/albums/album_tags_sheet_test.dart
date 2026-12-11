import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/albums/album_tags_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/views/albums/album_tags_sheet.dart';
import 'package:memories/views/theme/app_theme.dart';
import 'package:memories/views/widgets/app_buttons.dart';

import '../../view_models/albums/albums_fakes.dart';
import 'album_test_helpers.dart';

void main() {
  const lima = AlbumTag('lima', removable: true);
  const promo = AlbumTag('promo2026', removable: false);
  late FakeAlbumsRepository repository;
  late ProviderContainer container;

  /// La hoja abierta sobre un álbum con [tags].
  Future<void> openSheet(
    WidgetTester tester, {
    List<AlbumTag> tags = const [lima, promo],
  }) async {
    repository.onAlbum = (id) async => fakeAlbum('Viaje', id: id, tags: tags);
    container = ProviderContainer.test(
      overrides: [albumsRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(albumProvider('a1'), (_, _) {});
    await container.read(albumProvider('a1').future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showAlbumTagsSheet(context, 'a1'),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  setUp(() => repository = FakeAlbumsRepository());

  testWidgets('muestra las etiquetas; × solo en las que se pueden quitar', (
    tester,
  ) async {
    await openSheet(tester);

    expect(find.text('Etiquetas'), findsOneWidget);
    expect(find.text('#lima'), findsOneWidget);
    expect(find.text('#promo2026'), findsOneWidget);
    expect(find.byTooltip('Quitar #lima'), findsOneWidget);
    expect(find.byTooltip('Quitar #promo2026'), findsNothing);
    expect(
      find.text('Letras, números y _, sin espacios. Hasta 50.'),
      findsOneWidget,
    );
  });

  testWidgets('sin etiquetas: "Todavía no tiene etiquetas."', (tester) async {
    await openSheet(tester, tags: const []);
    expect(find.text('Todavía no tiene etiquetas.'), findsOneWidget);
  });

  testWidgets('"Agregar" está desactivado con el campo vacío', (tester) async {
    await openSheet(tester);
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();
    expect(repository.addedTags, isEmpty);
  });

  testWidgets('agrega con el botón: vacía el campo y la hoja sigue', (
    tester,
  ) async {
    repository.onAddTag = (_, name) async => [
      AlbumTag(name, removable: true),
      lima,
      promo,
    ];
    await openSheet(tester);

    await tester.enterText(fieldLabeled('Nueva etiqueta'), '#Cusco');
    await tapVisible(tester, find.text('Agregar'));

    expect(repository.addedTags, [('a1', 'cusco')]);
    expect(find.text('#cusco'), findsOneWidget);
    expect(find.text('Etiquetas'), findsOneWidget);
    final field = tester.widget<TextField>(fieldLabeled('Nueva etiqueta'));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('agrega con Enter', (tester) async {
    await openSheet(tester);

    await tester.enterText(fieldLabeled('Nueva etiqueta'), 'cusco');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(repository.addedTags, [('a1', 'cusco')]);
  });

  testWidgets('inválida: el error va bajo el campo y no se manda', (
    tester,
  ) async {
    await openSheet(tester);

    await tester.enterText(fieldLabeled('Nueva etiqueta'), 'machu picchu');
    await tapVisible(tester, find.text('Agregar'));

    expect(find.text(invalidTagMessage), findsOneWidget);
    expect(repository.addedTags, isEmpty);
  });

  testWidgets('quita con la × sin pedir confirmación', (tester) async {
    await openSheet(tester);

    await tester.tap(find.byTooltip('Quitar #lima'));
    await tester.pumpAndSettle();

    expect(repository.removedTags, [('a1', 'lima')]);
    expect(find.text('#lima'), findsNothing);
    expect(container.read(albumProvider('a1')).value!.tags, [promo]);
  });

  testWidgets('mientras quita una, las demás × no responden', (tester) async {
    final pending = Completer<void>();
    repository.onRemoveTag = (_, _) => pending.future;
    await openSheet(
      tester,
      tags: const [lima, AlbumTag('cusco', removable: true)],
    );

    await tester.tap(find.byTooltip('Quitar #lima'));
    await tester.pump();
    await tester.tap(find.byTooltip('Quitar #cusco'));
    await tester.pump();

    expect(repository.removedTags, [('a1', 'lima')]);
    pending.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('sin conexión: el mensaje de siempre y la etiqueta sigue', (
    tester,
  ) async {
    repository.onRemoveTag = (_, _) async =>
        throw const ApiError(ApiErrorCode.network);
    await openSheet(tester);

    await tester.tap(find.byTooltip('Quitar #lima'));
    await tester.pumpAndSettle();

    expect(find.text(AuthMessages.network), findsOneWidget);
    expect(find.text('#lima'), findsOneWidget);
  });

  testWidgets('403: avisa que el rol cambió', (tester) async {
    repository.onRemoveTag = (_, _) async =>
        throw const ApiError(ApiErrorCode.albumPermissionDenied);
    await openSheet(tester);

    await tester.tap(find.byTooltip('Quitar #lima'));
    await tester.pumpAndSettle();

    expect(find.text(tagRoleChangedMessage), findsOneWidget);
  });

  testWidgets('403 y además sin acceso: la hoja se cierra', (tester) async {
    await openSheet(tester);
    repository.onRemoveTag = (_, _) async =>
        throw const ApiError(ApiErrorCode.albumPermissionDenied);
    repository.onAlbum = (_) async =>
        throw const ApiError(ApiErrorCode.notFound);

    await tester.tap(find.byTooltip('Quitar #lima'));
    await tester.pumpAndSettle();

    expect(find.text('Etiquetas'), findsNothing);
    expect(find.text('Abrir'), findsOneWidget);
  });

  testWidgets('agregar una que ya tiene no la repite ni da error', (
    tester,
  ) async {
    repository.onAddTag = (_, _) async => [lima, promo];
    await openSheet(tester);

    await tester.enterText(fieldLabeled('Nueva etiqueta'), 'Lima');
    await tapVisible(tester, find.text('Agregar'));

    expect(find.text('#lima'), findsOneWidget);
    expect(find.text(invalidTagMessage), findsNothing);
  });

  testWidgets('404: la hoja se cierra', (tester) async {
    repository.onAddTag = (_, _) async =>
        throw const ApiError(ApiErrorCode.notFound);
    await openSheet(tester);
    repository.onAlbum = (_) async =>
        throw const ApiError(ApiErrorCode.notFound);

    await tester.enterText(fieldLabeled('Nueva etiqueta'), 'cusco');
    await tapVisible(tester, find.text('Agregar'));

    expect(find.text('Etiquetas'), findsNothing);
    expect(find.text('Abrir'), findsOneWidget);
  });

  group('con 10 etiquetas (RN-75)', () {
    final ten = [for (var i = 0; i < 10; i++) AlbumTag('t$i', removable: true)];
    const fullHelp =
        'Ya tiene 10 etiquetas, el máximo. Quita una para poner otra.';

    /// Se puede escribir: ni bloqueado por el tope ni esperando.
    bool fieldEnabled(WidgetTester tester) {
      final field = tester.widget<TextField>(fieldLabeled('Nueva etiqueta'));
      return (field.enabled ?? true) && !field.readOnly;
    }

    bool addEnabled(WidgetTester tester) =>
        tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed !=
        null;

    testWidgets('el campo y "Agregar" se desactivan con la ayuda del tope', (
      tester,
    ) async {
      await openSheet(tester, tags: ten);

      expect(fieldEnabled(tester), isFalse);
      expect(addEnabled(tester), isFalse);
      expect(find.text(fullHelp), findsOneWidget);
      // El mismo aspecto bloqueado que el correo en Editar perfil.
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });

    testWidgets('quitar una los vuelve a activar', (tester) async {
      await openSheet(tester, tags: ten);

      await tapVisible(tester, find.byTooltip('Quitar #t0'));

      expect(fieldEnabled(tester), isTrue);
      expect(find.text(fullHelp), findsNothing);
      expect(
        find.text('Letras, números y _, sin espacios. Hasta 50.'),
        findsOneWidget,
      );
      await tester.enterText(fieldLabeled('Nueva etiqueta'), 'otra');
      await tester.pump();
      expect(addEnabled(tester), isTrue);
    });

    testWidgets('al agregar la décima, el campo se desactiva', (tester) async {
      repository.onAddTag = (_, _) async => ten;
      await openSheet(tester, tags: ten.sublist(1));
      expect(fieldEnabled(tester), isTrue);

      await tester.enterText(fieldLabeled('Nueva etiqueta'), 't0');
      await tapVisible(tester, find.text('Agregar'));

      expect(find.text('#t0'), findsOneWidget);
      expect(fieldEnabled(tester), isFalse);
      expect(addEnabled(tester), isFalse);
      expect(find.text(fullHelp), findsOneWidget);
    });

    testWidgets('422 too_many_tags: el error va al campo y se recarga', (
      tester,
    ) async {
      repository.onAddTag = (_, _) async =>
          throw const ApiError(ApiErrorCode.tooManyTags);
      await openSheet(tester, tags: ten.sublist(1));
      // Otra persona llegó a 10 mientras se escribía.
      repository.onAlbum = (id) async => fakeAlbum('Viaje', id: id, tags: ten);

      await tester.enterText(fieldLabeled('Nueva etiqueta'), 'otra');
      await tapVisible(tester, find.text('Agregar'));

      expect(find.text(tooManyTagsMessage), findsOneWidget);
      expect(find.text('#t0'), findsOneWidget);
      expect(fieldEnabled(tester), isFalse);
      expect(addEnabled(tester), isFalse);
    });
  });
}
