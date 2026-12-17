import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../view_models/albums/place_picker_view_model.dart' show MapPoint;
import '../theme/app_colors.dart';
import 'map_tiles.dart';

/// Mapa de OpenStreetMap con el pin del lugar (HU-22, HU-23, design.md
/// §14.4). Fijo, salvo que tenga [onTap] (el selector). Cuando el punto
/// cambia, el mapa va hasta él.
class PhotoMap extends ConsumerStatefulWidget {
  const PhotoMap({
    super.key,
    required this.point,
    required this.height,
    required this.semanticLabel,
    this.onTap,
  });

  /// Dónde va el pin; sin punto se ve el mundo entero.
  final MapPoint? point;
  final double height;
  final String semanticLabel;
  final void Function(MapPoint point)? onTap;

  static const placeZoom = 15.0;
  static const worldZoom = 1.0;

  @override
  ConsumerState<PhotoMap> createState() => _PhotoMapState();
}

class _PhotoMapState extends ConsumerState<PhotoMap> {
  final _controller = MapController();

  // Uno por mapa y para siempre: `TileLayer` lo cierra al salir, y uno
  // nuevo en cada build dejaría conexiones abiertas.
  late final _tiles = ref.read(mapTilesProvider)();

  static const _pinSize = 32.0;

  static LatLng? _latLng(MapPoint? point) =>
      point == null ? null : LatLng(point.latitude, point.longitude);

  @override
  void didUpdateWidget(PhotoMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final center = _latLng(widget.point);
    if (center == null || widget.point == oldWidget.point) return;
    // En el selector, un toque no cambia el acercamiento que eligió la
    // persona; llegar a un lugar desde el mundo entero sí acerca.
    final keepZoom = widget.onTap != null && oldWidget.point != null;
    _controller.move(
      center,
      keepZoom ? _controller.camera.zoom : PhotoMap.placeZoom,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final center = _latLng(widget.point);
    final onTap = widget.onTap;
    return SizedBox(
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Semantics(
              label: widget.semanticLabel,
              image: true,
              child: ExcludeSemantics(
                child: FlutterMap(
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: center ?? const LatLng(0, 0),
                    initialZoom: center == null
                        ? PhotoMap.worldZoom
                        : PhotoMap.placeZoom,
                    backgroundColor: AppColors.mapBackground,
                    backgroundGridOptions: null,
                    interactionOptions: InteractionOptions(
                      flags: onTap == null
                          ? InteractiveFlag.none
                          : InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                    onTap: onTap == null
                        ? null
                        : (_, at) => onTap((
                            latitude: at.latitude,
                            longitude: at.longitude,
                          )),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: osmTilesUrl,
                      userAgentPackageName: mapUserAgentPackage,
                      tileProvider: _tiles,
                    ),
                    if (center != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: center,
                            width: _pinSize,
                            height: _pinSize,
                            // La punta del pin queda en el lugar.
                            alignment: Alignment.topCenter,
                            child: const MapPin(),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const Positioned(right: 6, bottom: 6, child: _Attribution()),
          ],
        ),
      ),
    );
  }
}

/// Pin de 32 px en `primary` con borde `surface` (V4Foto).
class MapPin extends StatelessWidget {
  const MapPin({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.location_on, size: 36, color: AppColors.surface),
        Icon(Icons.location_on, size: 30, color: AppColors.primary),
      ],
    );
  }
}

class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.mapAttribution,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        child: Text(
          osmAttribution,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.label,
          ),
        ),
      ),
    );
  }
}
