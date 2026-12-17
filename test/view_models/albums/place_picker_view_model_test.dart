import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/repositories/places_repository.dart';
import 'package:memories/view_models/albums/place_picker_view_model.dart';

import 'places_fakes.dart';

void main() {
  late FakePlacesRepository repository;

  ProviderContainer buildContainer([PhotoLocation? initial]) {
    final container = ProviderContainer.test(
      overrides: [placesRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(placePickerProvider(initial), (_, _) {});
    return container;
  }

  PlacePickerState stateOf(ProviderContainer container, [PhotoLocation? at]) =>
      container.read(placePickerProvider(at));

  PlacePickerViewModel picker(ProviderContainer container) =>
      container.read(placePickerProvider(null).notifier);

  setUp(() => repository = FakePlacesRepository());

  test('empieza sin lugar y sin poder usarlo', () {
    final state = stateOf(buildContainer());
    expect(state.chosen, isNull);
    expect(state.pin, isNull);
    expect(state.status, PlacePickerStatus.idle);
  });

  test('con el lugar de la foto, empieza con él y el pin ahí', () {
    const cusco = PhotoLocation('Cusco', -13.5, -71.9);
    final state = stateOf(buildContainer(cusco), cusco);
    expect(state.chosen, cusco);
    expect(state.pin, (latitude: -13.5, longitude: -71.9));
  });

  group('search', () {
    test('con menos de 2 letras avisa sin llamar a la API', () async {
      final container = buildContainer();

      await picker(container).search(' a ');

      expect(stateOf(container).message, shortQueryMessage);
      expect(repository.searches, isEmpty);
    });

    test('busca el texto sin espacios de más y muestra los lugares', () async {
      final container = buildContainer();

      final search = picker(container).search('  machu picchu ');
      expect(stateOf(container).status, PlacePickerStatus.searching);
      await search;

      final state = stateOf(container);
      expect(repository.searches, ['machu picchu']);
      expect(state.results, [machuPicchu, plazaDeArmas]);
      expect(state.status, PlacePickerStatus.idle);
      expect(state.message, isNull);
      expect(state.chosen, isNull);
    });

    test(
      'al buscar suelta el lugar anterior: solo se usa uno marcado con ✓',
      () async {
        const cusco = PhotoLocation('Cusco', -13.5, -71.9);
        final container = buildContainer(cusco);

        await container
            .read(placePickerProvider(cusco).notifier)
            .search('lima');

        final state = stateOf(container, cusco);
        expect(state.chosen, isNull);
        expect(state.selectedIndex, isNull);
        expect(state.pin, (latitude: -13.5, longitude: -71.9));
      },
    );

    test('sin resultados lo dice', () async {
      repository.onSearch = (_) async => const [];
      final container = buildContainer();

      await picker(container).search('zzzz');

      expect(stateOf(container).message, noResultsMessage);
    });

    for (final (code, message) in [
      (ApiErrorCode.tooManyPlaceSearches, tooManySearchesMessage),
      (ApiErrorCode.network, searchUnavailableMessage),
    ]) {
      test('${code.name}: $message', () async {
        repository.onSearch = (_) async => throw ApiError(code);
        final container = buildContainer();

        await picker(container).search('cusco');

        expect(stateOf(container).message, message);
        expect(stateOf(container).status, PlacePickerStatus.idle);
      });
    }
  });

  test('select marca el resultado, mueve el pin y arma el nombre', () async {
    final container = buildContainer();
    await picker(container).search('cusco');

    picker(container).select(0);

    final state = stateOf(container);
    expect(state.selectedIndex, 0);
    expect(
      state.chosen,
      const PhotoLocation('Machu Picchu, Cusco', -13.163141, -72.544963),
    );
    expect(state.pin, (latitude: -13.163141, longitude: -72.544963));
  });

  group('pickPoint', () {
    const point = (latitude: -13.2, longitude: -72.5);

    test('pone el pin, busca el nombre y lo deja marcado', () async {
      final container = buildContainer();

      final pick = picker(container).pickPoint(point);
      expect(stateOf(container).status, PlacePickerStatus.naming);
      expect(stateOf(container).chosen, isNull);
      await pick;

      final state = stateOf(container);
      expect(repository.reverses, [(-13.2, -72.5)]);
      expect(state.results, [machuPicchu]);
      expect(state.selectedIndex, 0);
      expect(state.chosen?.name, 'Machu Picchu, Cusco');
      // El pin queda donde se tocó.
      expect(state.pin, point);
    });

    test('sin nombre: "Lugar sin nombre" y no se puede usar', () async {
      repository.onReverse = (_, _) async => null;
      final container = buildContainer();

      await picker(container).pickPoint(point);

      final state = stateOf(container);
      expect(state.status, PlacePickerStatus.noName);
      expect(state.message, noNameMessage);
      expect(state.chosen, isNull);
      expect(state.pin, point);
    });

    test('si falla, el mismo estado con el error', () async {
      repository.onReverse = (_, _) async =>
          throw const ApiError(ApiErrorCode.network);
      final container = buildContainer();

      await picker(container).pickPoint(point);

      expect(stateOf(container).status, PlacePickerStatus.noName);
      expect(stateOf(container).message, searchUnavailableMessage);
    });

    test('gana el último toque aunque el primero responda después', () async {
      final first = Completer<Place?>();
      repository.onReverse = (latitude, _) =>
          latitude == 1 ? first.future : Future.value(plazaDeArmas);
      final container = buildContainer();

      final pick = picker(container).pickPoint((latitude: 1, longitude: 1));
      await picker(container).pickPoint((latitude: 2, longitude: 2));
      first.complete(machuPicchu);
      await pick;

      expect(stateOf(container).results, [plazaDeArmas]);
      expect(stateOf(container).pin, (latitude: 2.0, longitude: 2.0));
    });
  });
}
