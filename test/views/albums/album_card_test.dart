import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/views/albums/album_card.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../signed_in_app.dart';

void main() {
  // Las claves de FakeImage se repiten entre tests: una que falló en uno
  // quedaría en la caché como fallida para el siguiente.
  tearDown(() {
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  /// Inicio con un solo álbum, el de [cover].
  Future<void> pumpHome(
    WidgetTester tester, {
    AlbumCover? cover,
    FakePhotosRepository? photos,
  }) => SignedInApp.pump(
    tester,
    albums: FakeAlbumsRepository()
      ..onList = (_) async => AlbumPage(
        items: [fakeAlbum('Viaje', id: 'a1', cover: cover)],
        nextCursor: null,
      ),
    photos: photos,
  );

  Image? coverImage(WidgetTester tester) {
    final images = find.descendant(
      of: find.byType(AlbumCard),
      matching: find.byType(Image),
    );
    return images.evaluate().isEmpty ? null : tester.widget<Image>(images);
  }

  testWidgets('sin portada: solo el color de la categoría', (tester) async {
    await pumpHome(tester);

    expect(coverImage(tester), isNull);
    expect(find.text('Viajes'), findsOneWidget);
  });

  testWidgets('con una foto elegida muestra su miniatura', (tester) async {
    await pumpHome(tester, cover: const AlbumCover.photo('f1'));

    expect(coverImage(tester)?.image, FakeImage('a1/f1/thumbnail'));
  });

  testWidgets('con una imagen subida muestra la de la portada', (tester) async {
    await pumpHome(tester, cover: const AlbumCover.upload());

    expect(coverImage(tester)?.image, FakeImage('a1/cover'));
  });

  testWidgets('cuando la imagen llega, la oscurece abajo para la categoría', (
    tester,
  ) async {
    final photos = FakePhotosRepository()..imageBytes = onePixelPng;
    await pumpHome(tester, cover: const AlbumCover.photo('f1'), photos: photos);
    expect(find.byKey(albumCoverShadeKey), findsNothing);

    await tester.runAsync(() async {
      final image = coverImage(tester)!.image;
      await precacheImage(image, tester.element(find.byType(AlbumCard)));
    });
    await tester.pump();

    expect(find.byKey(albumCoverShadeKey), findsOneWidget);
    expect(find.text('Viajes'), findsOneWidget);
  });

  testWidgets('si la imagen falla, queda el color y la categoría', (
    tester,
  ) async {
    await pumpHome(tester, cover: const AlbumCover.upload());
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(find.byKey(albumCoverShadeKey), findsNothing);
    expect(find.text('Viajes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
