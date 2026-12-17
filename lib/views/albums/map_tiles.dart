import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Teselas de OpenStreetMap (D99, RN-34). Su política pide atribución y no
/// permite uso masivo: el proveedor para producción está en "Pendientes para
/// el lanzamiento". Cambiarlo es cambiar esta URL.
const osmTilesUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Lo que OpenStreetMap pide ver junto al mapa (P6: sin enlace por ahora).
const osmAttribution = '© colaboradores de OpenStreetMap';

/// Quién pide las teselas en Android (la política de OpenStreetMap pide
/// identificarse); en web el navegador manda la página de origen.
const mapUserAgentPackage = 'io.github.proyectomemories.memories';

/// Crea el proveedor de teselas de cada mapa: `TileLayer` lo cierra al
/// salir, así que no se comparte. Las pruebas lo cambian por uno sin red.
final mapTilesProvider = Provider<TileProvider Function()>(
  (ref) => NetworkTileProvider.new,
);
