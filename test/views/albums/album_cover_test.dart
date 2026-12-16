import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/views/albums/photo_grid.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/photos_fakes.dart';
import '../signed_in_app.dart';

void main() {
  /// El álbum del dueño, con [cover], y su hoja "Portada" abierta.
  Future<SignedInApp> openCoverSheet(
    WidgetTester tester, {
    AlbumCover? cover,
    FakePhotosRepository? photos,
    FakePhotoPicker? picker,
  }) async {
    Album album() => Album(
      id: 'a1',
      name: 'Viaje',
      category: const AlbumCategory.base(AlbumBaseCategory.travel),
      description: null,
      dates: null,
      role: AlbumRole.owner,
      cover: cover,
    );
    final albums = FakeAlbumsRepository()..onAlbum = (_) async => album();
    final repository = (photos ?? FakePhotosRepository())
      ..onSetCover = ((_) async => album())
      ..onUploadCover = ((_) async => album());
    final app = await SignedInApp.pump(
      tester,
      albums: albums,
      photos: repository,
      picker: picker,
    );
    app.container.read(routerProvider).go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Más opciones del álbum'));
    await tester.pumpAndSettle();
    expect(find.text('Elegir, subir o quitar'), findsOneWidget);
    await tester.tap(find.text('Portada'));
    await tester.pumpAndSettle();
    return app;
  }

  testWidgets('sin portada: lo dice y no ofrece quitarla', (tester) async {
    await openCoverSheet(tester);

    expect(find.text('Sin portada'), findsOneWidget);
    expect(find.text('Elegir una foto del álbum'), findsOneWidget);
    expect(find.text('Subir una imagen'), findsOneWidget);
    expect(find.text('Quitar portada'), findsNothing);
  });

  testWidgets('"Quitar portada" la quita sin confirmar y avisa', (
    tester,
  ) async {
    final app = await openCoverSheet(
      tester,
      cover: const AlbumCover.photo('f1'),
    );
    expect(find.text('Portada actual'), findsOneWidget);

    await tester.tap(find.text('Quitar portada'));
    await tester.pumpAndSettle();

    expect(app.photos.coverRemovals, ['a1']);
    expect(find.text('Portada quitada.'), findsOneWidget);
    expect(find.text('Quitar portada'), findsNothing);
  });

  testWidgets('"Subir una imagen" la sube como portada y avisa', (
    tester,
  ) async {
    final picker = FakePhotoPicker()..one = fakePicked('portada.jpg');
    final app = await openCoverSheet(tester, picker: picker);

    await tester.tap(find.text('Subir una imagen'));
    await tester.pumpAndSettle();

    expect(app.photos.coverUploads.single.$2.name, 'portada.jpg');
    expect(app.photos.uploads, isEmpty);
    expect(find.text('Portada actualizada.'), findsOneWidget);
  });

  testWidgets('si la imagen pesa más de 5 MB, lo dice en la hoja', (
    tester,
  ) async {
    final picker = FakePhotoPicker()..one = fakePicked('grande.jpg');
    final photos = FakePhotosRepository();
    final app = await openCoverSheet(tester, photos: photos, picker: picker);
    app.photos.onUploadCover = (_) async =>
        throw const ApiError(ApiErrorCode.photoTooLarge);

    await tester.tap(find.text('Subir una imagen'));
    await tester.pumpAndSettle();

    expect(find.text('Pesa más de 5 MB.'), findsOneWidget);
    expect(find.text('Subir una imagen'), findsOneWidget);
  });

  testWidgets('"Elegir una foto": la cuadrícula; tocar una la pone', (
    tester,
  ) async {
    final app = await openCoverSheet(tester);

    await tester.tap(find.text('Elegir una foto del álbum'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.chooseCover('a1'));
    expect(find.text('Toca la foto que quieres de portada.'), findsOneWidget);

    await tester.tap(find.byType(PhotoTile).last);
    await tester.pumpAndSettle();

    expect(app.photos.coverChoices, [('a1', 'f1')]);
    expect(app.location, AppRoutes.album('a1'));
    expect(find.text('Portada actualizada.'), findsOneWidget);
  });

  testWidgets('el editor no ve "⋯", así que tampoco "Portada"', (tester) async {
    final albums = FakeAlbumsRepository()
      ..onAlbum = (id) async =>
          fakeAlbum('Viaje', id: id, role: AlbumRole.editor);
    final app = await SignedInApp.pump(tester, albums: albums);
    app.container.read(routerProvider).go(AppRoutes.album('a1'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Más opciones del álbum'), findsNothing);
  });
}
