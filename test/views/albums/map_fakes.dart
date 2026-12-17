// Teselas sin red para los widget tests del mapa (sin `main`).
import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:memories/views/albums/map_tiles.dart';

import '../../view_models/albums/photos_fakes.dart' show onePixelPng;

/// Cada tesela es un PNG de 1 píxel: `flutter_test` no deja salir a la red.
class FakeTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(onePixelPng);
}

final fakeMapTiles = mapTilesProvider.overrideWithValue(FakeTileProvider.new);
