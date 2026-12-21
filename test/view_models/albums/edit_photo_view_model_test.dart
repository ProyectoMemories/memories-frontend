import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/edit_photo_view_model.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';

const albumId = 'a1';

void main() {
  late FakePhotosRepository photos;
  final albums = FakeAlbumsRepository();
  final photo = fakePhoto('f1');
  final args = (albumId: albumId, photo: photo);

  Future<ProviderContainer> buildContainer() async {
    final container = ProviderContainer.test(
      overrides: [
        photosRepositoryProvider.overrideWithValue(photos),
        albumsRepositoryProvider.overrideWithValue(albums),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    // Como en la app: "Foto" tiene la lista abierta debajo.
    container
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(editPhotoProvider(args), (_, _) {});
    await container.read(albumPhotosProvider(albumId).future);
    return container;
  }

  EditPhotoViewModel vm(ProviderContainer container) =>
      container.read(editPhotoProvider(args).notifier);

  EditPhotoState stateOf(ProviderContainer container) =>
      container.read(editPhotoProvider(args));

  String? notice(ProviderContainer container) =>
      container.read(albumNoticeProvider.notifier).take(AlbumNoticePlace.photo);

  setUp(() {
    photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(
        items: [
          fakePhoto('f2', takenOn: const PhotoDate(2026, 4)),
          photo,
        ],
        nextCursor: null,
      );
  });

  test('empieza con la fecha y el lugar de la foto, sin cambios', () async {
    final container = await buildContainer();

    final state = stateOf(container);
    expect(state.date, photo.takenOn);
    expect(state.location, isNull);
    expect(state.hasChanges, isFalse);
  });

  test('sin cambios no llama a la API', () async {
    final container = await buildContainer();

    expect(await vm(container).save(), isFalse);
    expect(photos.updates, isEmpty);
  });

  test('volver a la fecha de antes no cuenta como cambio', () async {
    final container = await buildContainer();
    vm(container)
      ..setDate(const PhotoDate(2025, 1))
      ..setDate(photo.takenOn);

    expect(stateOf(container).hasChanges, isFalse);
  });

  test('manda solo lo que cambió', () async {
    final container = await buildContainer();
    vm(container).setLocation(fakeCusco);

    await vm(container).save();

    final changes = photos.updates.single.$3;
    expect(photos.updates.single.$2, 'f1');
    expect(changes.date, isNull);
    expect(changes.locationChanged, isTrue);
    expect(changes.location, fakeCusco);
  });

  test('al guardar la deja en su lugar de la lista y avisa', () async {
    final container = await buildContainer();
    vm(container).setDate(const PhotoDate(2026, 6));

    expect(await vm(container).save(), isTrue);

    final items = container.read(albumPhotosProvider(albumId)).value!.items;
    // Cambiar la fecha no la mueve (RN-89).
    expect(items.map((p) => p.id), ['f2', 'f1']);
    expect(items.last.takenOn, const PhotoDate(2026, 6));
    expect(notice(container), photoUpdatedNotice);
  });

  test('mientras guarda, un segundo toque no hace nada', () async {
    final gate = Completer<void>();
    photos.onUpdate = (id, changes) async {
      await gate.future;
      return fakePhoto(id);
    };
    final container = await buildContainer();
    vm(container).setDate(const PhotoDate(2025, 1));

    final first = vm(container).save();
    expect(stateOf(container).isSaving, isTrue);
    expect(await vm(container).save(), isFalse);
    gate.complete();
    await first;

    expect(photos.updates, hasLength(1));
  });

  test('404: avisa que ya no está, recarga la lista y cierra', () async {
    photos.onUpdate = (_, _) async =>
        throw const ApiError(ApiErrorCode.notFound);
    final container = await buildContainer();
    vm(container).setDate(const PhotoDate(2025, 1));

    expect(await vm(container).save(), isTrue);

    expect(notice(container), photoGoneNotice);
    expect(container.read(albumPhotosProvider(albumId)).isLoading, isTrue);
  });

  for (final (code, message) in [
    (ApiErrorCode.albumPermissionDenied, editPhotoDeniedMessage),
    (
      ApiErrorCode.invalidPhotoDate,
      'Elige una fecha válida que no esté en el futuro.',
    ),
    (ApiErrorCode.invalidLocation, editInvalidLocationMessage),
    (ApiErrorCode.network, AuthMessages.network),
  ]) {
    test('${code.name}: la hoja queda abierta con "$message"', () async {
      photos.onUpdate = (_, _) async => throw ApiError(code);
      final container = await buildContainer();
      vm(container).setLocation(fakeCusco);

      expect(await vm(container).save(), isFalse);

      final state = stateOf(container);
      expect(state.errorMessage, message);
      expect(state.isSaving, isFalse);
      // Lo elegido no se pierde.
      expect(state.location, fakeCusco);
    });
  }
}
