import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/repositories/photo_saver.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/memories/download_memory_view_model.dart';
import 'package:memories/view_models/memories/memory_view_model.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import '../albums/photos_fakes.dart' show FakePhotoSaver;
import 'memories_fakes.dart';

const args = (albumId: 'a1', memoryId: 'm1');

void main() {
  late FakeMemoriesRepository repository;
  late FakePhotoSaver saver;
  final book = fakeMemory('m1', title: 'Viaje', pageCount: 3);

  ProviderContainer buildContainer() {
    final container = ProviderContainer.test(
      overrides: [
        memoriesRepositoryProvider.overrideWithValue(repository),
        photoSaverProvider.overrideWithValue(saver),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container.listen(downloadMemoryProvider(args), (_, _) {});
    return container;
  }

  Future<String?> download(
    ProviderContainer container,
    Memory memory, {
    int? page,
  }) => container
      .read(downloadMemoryProvider(args).notifier)
      .download(memory, page: page);

  setUp(() {
    repository = FakeMemoriesRepository();
    saver = FakePhotoSaver();
  });

  test('una página: la baja con su nombre y avisa', () async {
    final container = buildContainer();

    final message = await download(container, book, page: 2);

    expect(message, memorySavedNotice);
    expect(repository.downloadCalls, [('m1', 2)]);
    expect(saver.saved.single.$2, 'Viaje-02.jpg');
    expect(saver.saved.single.$3, 'image/jpeg');
  });

  test('todas: las baja una por una, en orden', () async {
    final container = buildContainer();

    await download(container, book);

    expect(repository.downloadCalls, [('m1', 1), ('m1', 2), ('m1', 3)]);
    expect(saver.saved.map((file) => file.$2), [
      'Viaje-01.jpg',
      'Viaje-02.jpg',
      'Viaje-03.jpg',
    ]);
  });

  test('un collage va sin número; en web dice "descargado"', () async {
    saver = FakePhotoSaver(savesToGallery: false);
    final container = buildContainer();
    final collage = fakeMemory(
      'm1',
      title: 'Cusco',
      type: MemoryType.collage,
      pageCount: 1,
    );

    final message = await download(container, collage, page: 1);

    expect(message, memoryDownloadedNotice);
    expect(saver.saved.single.$2, 'Cusco.jpg');
  });

  test('mientras baja, el estado es true y no baja dos veces', () async {
    final container = buildContainer();

    final first = download(container, book, page: 1);
    expect(container.read(downloadMemoryProvider(args)), isTrue);
    expect(await download(container, book, page: 1), isNull);
    await first;

    expect(container.read(downloadMemoryProvider(args)), isFalse);
    expect(repository.downloadCalls, hasLength(1));
  });

  test('si falla a la mitad, para y lo dice', () async {
    repository.onDownload = (position) async => position == 2
        ? throw const ApiError(ApiErrorCode.network)
        : (bytes: Uint8List(1), contentType: 'image/jpeg');
    final container = buildContainer();

    final message = await download(container, book);

    expect(message, memoryDownloadNetworkMessage);
    expect(repository.downloadCalls, [('m1', 1), ('m1', 2)]);
    expect(saver.saved, hasLength(1));
  });

  test('sin permiso o sin espacio, los mensajes de A4c', () async {
    final container = buildContainer();

    saver.error = const PhotoSaveError(PhotoSaveProblem.denied);
    expect(await download(container, book, page: 1), memorySaveDeniedMessage);
    saver.error = const PhotoSaveError(PhotoSaveProblem.noSpace);
    expect(await download(container, book, page: 1), memorySaveNoSpaceMessage);
  });

  test('si otro lo borró, lo dice y el visor lo vuelve a pedir', () async {
    repository.onDownload = (_) async =>
        throw const ApiError(ApiErrorCode.notFound);
    final container = buildContainer()..listen(memoryProvider(args), (_, _) {});
    await container.read(memoryProvider(args).future);
    final before = repository.getCalls.length;

    expect(await download(container, book, page: 1), memoryGoneMessage);
    await container.pump();

    expect(repository.getCalls.length, before + 1);
  });
}
