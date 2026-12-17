import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/repositories/places_repository.dart';
import 'package:memories/view_models/albums/place_picker_view_model.dart';
import 'package:memories/views/albums/photo_map.dart';
import 'package:memories/views/albums/place_picker_view.dart';
import 'package:memories/views/theme/app_theme.dart';

import '../../view_models/albums/places_fakes.dart';
import 'map_fakes.dart';

void main() {
  late FakePlacesRepository places;

  setUp(() => places = FakePlacesRepository());

  /// Una pantalla con un botón que abre el selector; lo elegido queda en
  /// la lista que devuelve.
  Future<List<PhotoLocation?>> open(
    WidgetTester tester, {
    PhotoLocation? initial,
  }) async {
    final results = <PhotoLocation?>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesRepositoryProvider.overrideWithValue(places),
          fakeMapTiles,
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => results.add(
                  await showPlacePicker(context, initial: initial),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return results;
  }

  Finder useButton() => find.widgetWithText(FilledButton, 'Usar este lugar');

  bool canUse(WidgetTester tester) =>
      tester.widget<FilledButton>(useButton()).onPressed != null;

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  testWidgets('buscar, elegir y usar devuelve el lugar con su región', (
    tester,
  ) async {
    final results = await open(tester);
    expect(find.text('Lugar de la foto'), findsOneWidget);
    expect(find.text(PlacePickerView.note), findsOneWidget);
    expect(canUse(tester), isFalse);

    await search(tester, 'machu');
    expect(places.searches, ['machu']);
    expect(find.text('Aguas Calientes, Cusco, Perú'), findsOneWidget);
    expect(find.text('Plaza de Armas'), findsOneWidget);

    await tester.tap(find.text('Machu Picchu'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsNWidgets(2));
    expect(find.byType(MapPin), findsOneWidget);
    expect(canUse(tester), isTrue);

    await tester.tap(useButton());
    await tester.pumpAndSettle();
    expect(results, [
      const PhotoLocation('Machu Picchu, Cusco', -13.163141, -72.544963),
    ]);
  });

  testWidgets('el botón "Buscar" también busca', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'cusco');

    await tester.tap(find.byTooltip('Buscar'));
    await tester.pumpAndSettle();

    expect(places.searches, ['cusco']);
  });

  testWidgets('con una letra avisa sin buscar', (tester) async {
    await open(tester);

    await search(tester, 'c');

    expect(find.text(shortQueryMessage), findsOneWidget);
    expect(places.searches, isEmpty);
  });

  testWidgets('sin resultados y con error lo dice', (tester) async {
    places.onSearch = (_) async => const [];
    await open(tester);
    await search(tester, 'zzzz');
    expect(find.text(noResultsMessage), findsOneWidget);

    places.onSearch = (_) async =>
        throw const ApiError(ApiErrorCode.tooManyPlaceSearches);
    await search(tester, 'cusco');
    expect(find.text(tooManySearchesMessage), findsOneWidget);
  });

  testWidgets('tocar el mapa sin nombre: "Lugar sin nombre" y no se usa', (
    tester,
  ) async {
    places.onReverse = (_, _) async => null;
    await open(tester);

    await tester.tap(find.byType(FlutterMap));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(places.reverses, hasLength(1));
    expect(find.text('Lugar sin nombre'), findsOneWidget);
    expect(find.text(noNameMessage), findsOneWidget);
    expect(find.byType(MapPin), findsOneWidget);
    expect(canUse(tester), isFalse);
  });

  testWidgets('tocar el mapa con nombre lo deja elegido', (tester) async {
    await open(tester);

    await tester.tap(find.byType(FlutterMap));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Machu Picchu'), findsOneWidget);
    expect(canUse(tester), isTrue);
  });

  testWidgets('con el lugar de la foto empieza marcado; volver no cambia', (
    tester,
  ) async {
    const cusco = PhotoLocation('Cusco, Perú', -13.5, -71.9);
    final results = await open(tester, initial: cusco);

    expect(find.text('Cusco, Perú'), findsOneWidget);
    expect(canUse(tester), isTrue);
    expect(find.byType(MapPin), findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(results, [null]);
  });
}
