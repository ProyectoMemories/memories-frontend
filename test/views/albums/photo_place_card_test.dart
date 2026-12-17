import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/views/albums/photo_map.dart';
import 'package:memories/views/albums/photo_place_card.dart';
import 'package:memories/views/theme/app_theme.dart';

import '../../view_models/albums/photos_fakes.dart' show fakeCusco;
import 'map_fakes.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    ProviderScope(
      overrides: [fakeMapTiles],
      child: MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: child),
      ),
    ),
  );

  testWidgets('sin botones: mapa con pin, atribución y nombre', (tester) async {
    await pump(
      tester,
      const PhotoPlaceCard(location: fakeCusco, mapHeight: 96),
    );
    await tester.pumpAndSettle();

    expect(find.text('Machu Picchu, Cusco'), findsOneWidget);
    expect(find.text('© colaboradores de OpenStreetMap'), findsOneWidget);
    expect(find.byType(MapPin), findsOneWidget);
    expect(find.text('Cambiar'), findsNothing);
    expect(find.byTooltip('Quitar lugar'), findsNothing);
    expect(
      find.bySemanticsLabel('Mapa de Machu Picchu, Cusco'),
      findsOneWidget,
    );
    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.interactionOptions.flags, InteractiveFlag.none);
    expect(map.options.initialZoom, PhotoMap.placeZoom);
  });

  testWidgets('"Cambiar" y "Quitar lugar" llaman a quien la usa', (
    tester,
  ) async {
    var changes = 0;
    var removals = 0;
    await pump(
      tester,
      PhotoPlaceCard(
        location: fakeCusco,
        mapHeight: 80,
        onChange: () => changes++,
        onRemove: () => removals++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cambiar'));
    await tester.tap(find.byTooltip('Quitar lugar'));

    expect((changes, removals), (1, 1));
    expect(tester.getSize(find.byTooltip('Quitar lugar')).height, 44);
  });

  testWidgets('el mapa con onTap se mueve y devuelve el punto tocado', (
    tester,
  ) async {
    final taps = <({double latitude, double longitude})>[];
    await pump(
      tester,
      PhotoMap(
        point: null,
        height: 150,
        semanticLabel: 'Mapa',
        onTap: taps.add,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MapPin), findsNothing);
    await tester.tap(find.byType(FlutterMap));
    // El mapa espera por si es un doble toque (acercar).
    await tester.pump(const Duration(milliseconds: 500));

    expect(taps, hasLength(1));
  });

  testWidgets('si el punto cambia, el pin va al nuevo', (tester) async {
    const other = PhotoLocation('Lima, Perú', -12.04, -77.03);
    Widget map(PhotoLocation at) => PhotoMap(
      point: (latitude: at.latitude, longitude: at.longitude),
      height: 96,
      semanticLabel: 'Mapa',
    );
    await pump(tester, map(fakeCusco));
    await tester.pumpAndSettle();

    await pump(tester, map(other));
    await tester.pumpAndSettle();

    final marker = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
    expect(marker.markers.single.point.latitude, -12.04);
    final camera = MapCamera.of(tester.element(find.byType(MapPin)));
    expect(camera.center.latitude, closeTo(-12.04, 1e-6));
  });
}
