import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/photo.dart';
import '../../repositories/places_repository.dart';
import '../form_status.dart';

/// En qué está "Lugar de la foto" (HU-23).
enum PlacePickerStatus {
  /// Esperando: con o sin resultados.
  idle,

  /// Buscando el texto escrito.
  searching,

  /// Buscando el nombre del punto tocado en el mapa.
  naming,

  /// El punto tocado no tiene nombre (o no se pudo saber): no se puede usar.
  noName,
}

/// Un punto del mapa, sin tipos de `latlong2` fuera de las vistas.
typedef MapPoint = ({double latitude, double longitude});

@immutable
class PlacePickerState {
  const PlacePickerState({
    this.results = const [],
    this.selectedIndex,
    this.chosen,
    this.pin,
    this.status = PlacePickerStatus.idle,
    this.message,
  });

  final List<Place> results;

  /// El resultado marcado con ✓.
  final int? selectedIndex;

  /// Lo que devuelve "Usar este lugar"; sin él, el botón no se puede tocar.
  final PhotoLocation? chosen;

  /// Dónde va el pin del mapa.
  final MapPoint? pin;
  final PlacePickerStatus status;

  /// Un error, o "sin resultados", para mostrar bajo el campo.
  final String? message;

  bool get isBusy =>
      status == PlacePickerStatus.searching ||
      status == PlacePickerStatus.naming;
}

const shortQueryMessage = 'Escribe al menos 2 letras.';
const noResultsMessage =
    'No encontramos ese lugar. Prueba con otro nombre o toca el mapa.';
const tooManySearchesMessage = 'Espera un momento antes de buscar otra vez.';
const searchUnavailableMessage =
    'No pudimos buscar lugares ahora. Intenta de nuevo o marca el punto en '
    'el mapa.';
const noNameMessage = 'Toca otro punto o busca el lugar.';

/// "Lugar de la foto" (HU-23, design.md §14.3). Empieza con el lugar que la
/// foto ya tenía, si tenía.
class PlacePickerViewModel extends Notifier<PlacePickerState>
    with SetIfMounted {
  PlacePickerViewModel(this._initial);

  final PhotoLocation? _initial;

  /// Sube con cada pedido: una respuesta vieja (dos toques seguidos en el
  /// mapa, o buscar mientras se nombraba un punto) se descarta.
  int _request = 0;

  @override
  PlacePickerState build() {
    final initial = _initial;
    return PlacePickerState(
      chosen: initial,
      pin: initial == null
          ? null
          : (latitude: initial.latitude, longitude: initial.longitude),
    );
  }

  /// Busca al tocar "Buscar" o Enter, nunca letra por letra (D99).
  Future<void> search(String text) async {
    final query = text.trim();
    if (query.length < 2) {
      state = _copy(status: state.status, message: shortQueryMessage);
      return;
    }
    final request = ++_request;
    // Los resultados reemplazan la fila del lugar anterior: si siguiera
    // elegido, "Usar este lugar" devolvería algo que ya no se ve.
    state = PlacePickerState(
      pin: state.pin,
      status: PlacePickerStatus.searching,
    );
    List<Place> found = const [];
    final error = await callApi(() async {
      found = await ref.read(placesRepositoryProvider).search(query);
    }, 'al buscar un lugar');
    if (request != _request) return;
    setIfMounted(
      _copy(
        results: found,
        message: error != null
            ? _errorText(error)
            : (found.isEmpty ? noResultsMessage : null),
      ),
    );
  }

  /// Marca un resultado: el pin va ahí y se puede usar.
  void select(int index) {
    if (index >= state.results.length) return;
    _request++;
    final place = state.results[index];
    state = PlacePickerState(
      results: state.results,
      selectedIndex: index,
      chosen: place.toLocation(),
      pin: (latitude: place.latitude, longitude: place.longitude),
    );
  }

  /// El punto tocado en el mapa: la API le pone nombre (P2 del backend).
  Future<void> pickPoint(MapPoint point) async {
    final request = ++_request;
    state = PlacePickerState(pin: point, status: PlacePickerStatus.naming);
    Place? place;
    final error = await callApi(() async {
      place = await ref
          .read(placesRepositoryProvider)
          .reverse(point.latitude, point.longitude);
    }, 'al buscar el nombre de un punto');
    if (request != _request || !ref.mounted) return;
    final named = place;
    state = named == null
        ? PlacePickerState(
            pin: point,
            status: PlacePickerStatus.noName,
            message: error == null ? noNameMessage : _errorText(error),
          )
        : PlacePickerState(
            results: [named],
            selectedIndex: 0,
            chosen: named.toLocation(),
            pin: point,
          );
  }

  /// Un estado nuevo con lo elegido y el pin de antes.
  PlacePickerState _copy({
    List<Place>? results,
    PlacePickerStatus status = PlacePickerStatus.idle,
    String? message,
  }) {
    final keepsSelection = results == null;
    return PlacePickerState(
      results: results ?? state.results,
      selectedIndex: keepsSelection ? state.selectedIndex : null,
      chosen: state.chosen,
      pin: state.pin,
      status: status,
      message: message,
    );
  }

  static String _errorText(ApiError error) =>
      error.code == ApiErrorCode.tooManyPlaceSearches
      ? tooManySearchesMessage
      : searchUnavailableMessage;
}

final placePickerProvider = NotifierProvider.autoDispose
    .family<PlacePickerViewModel, PlacePickerState, PhotoLocation?>(
      PlacePickerViewModel.new,
    );
