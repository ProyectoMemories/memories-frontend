import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/descriptions_repository.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_texts_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/memories/album_memories_view_model.dart';
import 'package:memories/view_models/memories/memory_draft_view_model.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import '../albums/albums_fakes.dart';
import '../albums/photos_fakes.dart';
import '../albums/texts_fakes.dart';
import 'memories_fakes.dart';

const albumId = 'a1';

void main() {
  late FakeMemoriesRepository memories;
  late FakePhotosRepository photos;
  late FakeDescriptionsRepository texts;
  late FakeAlbumsRepository albums;
  final withText = fakePhoto('f1', description: fakeText('d1', photoId: 'f1'));
  final plain = fakePhoto('f2');
  final loose = fakeText('t1');

  ProviderContainer buildContainer() {
    final container = ProviderContainer.test(
      overrides: [
        memoriesRepositoryProvider.overrideWithValue(memories),
        photosRepositoryProvider.overrideWithValue(photos),
        descriptionsRepositoryProvider.overrideWithValue(texts),
        albumsRepositoryProvider.overrideWithValue(albums),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(memoryDraftProvider(albumId), (_, _) {})
      ..listen(albumProvider(albumId), (_, _) {})
      ..listen(albumMemoriesProvider(albumId), (_, _) {})
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(albumTextsProvider(albumId), (_, _) {});
    return container;
  }

  MemoryDraftViewModel draftOf(ProviderContainer container) =>
      container.read(memoryDraftProvider(albumId).notifier);

  MemoryDraft stateOf(ProviderContainer container) =>
      container.read(memoryDraftProvider(albumId));

  setUp(() {
    memories = FakeMemoriesRepository();
    photos = FakePhotosRepository()
      ..onPhotos = (_) async =>
          PhotoPage(items: [withText, plain], nextCursor: null);
    texts = FakeDescriptionsRepository()
      ..onList = (_) async => DescriptionPage(items: [loose], nextCursor: null);
    albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, memoryCount: 2);
  });

  test('numera las fotos entre las fotos, como en el paso 2 (D110)', () {
    final container = buildContainer();
    draftOf(container)
      ..togglePhoto(plain)
      ..toggleText(loose)
      ..togglePhoto(withText);
    expect(stateOf(container).numberOf('f2'), 1);
    expect(stateOf(container).numberOf('t1'), 1);
    expect(stateOf(container).numberOf('f1'), 2);
    expect(stateOf(container).photosWithTextNumbers, [2]);

    draftOf(container).togglePhoto(plain);

    expect(stateOf(container).numberOf('f2'), isNull);
    expect(stateOf(container).numberOf('f1'), 1);
    expect(stateOf(container).numberOf('t1'), 1);
    expect(
      (stateOf(container).photoCount, stateOf(container).textCount),
      (1, 1),
    );
  });

  test('una foto con texto entra con él (P3)', () {
    final container = buildContainer();
    draftOf(container)
      ..togglePhoto(withText)
      ..togglePhoto(plain);

    expect(stateOf(container).photosWithTextNumbers, [1]);
    expect(stateOf(container).type, MemoryType.book);
  });

  test('solo fotos sin texto: collage de una página; con texto: libro', () {
    final container = buildContainer();
    draftOf(container).togglePhoto(plain);
    expect(stateOf(container).type, MemoryType.collage);
    expect(stateOf(container).minPages, 1);

    draftOf(container).toggleText(loose);
    expect(stateOf(container).type, MemoryType.book);
    // El texto suelto va en la página de la foto (RN-95).
    expect(stateOf(container).minPages, 1);
    expect(stateOf(container).textsJoinPhotos, isTrue);
  });

  test('un libro sin fotos tiene una página por texto', () {
    final container = buildContainer();
    draftOf(container).toggleText(loose);

    expect(stateOf(container).minPages, 1);
    expect(stateOf(container).textsJoinPhotos, isFalse);
  });

  test('no pasa de 10 fotos y lo avisa (RN-31); los textos no cuentan', () {
    final container = buildContainer();
    for (var i = 0; i < maxPhotosPerMemory; i++) {
      draftOf(container).togglePhoto(fakePhoto('p$i'));
    }
    draftOf(container).toggleText(loose);
    expect(stateOf(container).isFull, isTrue);

    draftOf(container).togglePhoto(fakePhoto('otra'));

    expect(stateOf(container).photoCount, maxPhotosPerMemory);
    expect(stateOf(container).photoLimitReached, isTrue);
    // Soltar una sí se puede, y el aviso se va.
    draftOf(container).togglePhoto(fakePhoto('p0'));
    expect(stateOf(container).photoLimitReached, isFalse);
  });

  test('quitar y poner texto; una foto sin texto no lo gana', () {
    final container = buildContainer();
    draftOf(container)
      ..togglePhoto(withText)
      ..togglePhoto(plain)
      ..setWithText('f1', withText: false)
      ..setWithText('f2', withText: true);
    expect(stateOf(container).type, MemoryType.collage);

    draftOf(container).setWithText('f1', withText: true);
    expect(stateOf(container).type, MemoryType.book);
  });

  test('fotos y textos se mueven cada uno entre los suyos (D110)', () {
    final container = buildContainer();
    final second = fakeText('t2');
    draftOf(container)
      ..togglePhoto(withText)
      ..toggleText(loose)
      ..togglePhoto(plain)
      ..toggleText(second)
      // La primera foto al final de las fotos: el texto t1 no se mueve.
      ..movePhoto(0, 1);
    expect(stateOf(container).entries.map((entry) => entry.id), [
      'f2',
      't1',
      'f1',
      't2',
    ]);

    draftOf(container).moveText(1, 0);
    expect(stateOf(container).entries.map((entry) => entry.id), [
      'f2',
      't2',
      'f1',
      't1',
    ]);
    expect(stateOf(container).photos.map((photo) => photo.id), ['f2', 'f1']);
    expect(stateOf(container).texts.map((text) => text.id), ['t2', 't1']);
  });

  test('cada texto suelto dice con qué foto sale, parejo (RN-95)', () {
    List<int?> numbers(int photos, int texts) {
      final draft = MemoryDraft(
        entries: [
          for (var i = 0; i < photos; i++)
            DraftPhoto(fakePhoto('p$i'), withText: false),
          for (var i = 0; i < texts; i++) DraftText(fakeText('t$i')),
        ],
      );
      return [for (var i = 0; i < texts; i++) draft.photoNumberOfText(i)];
    }

    expect(numbers(2, 2), [1, 2]);
    expect(numbers(2, 3), [1, 1, 2]);
    expect(numbers(3, 2), [1, 2]);
    expect(numbers(2, 5), [1, 1, 1, 2, 2]);
    expect(numbers(0, 2), [null, null]);
  });

  test('next solo con algo elegido; back conserva todo', () {
    final container = buildContainer();
    draftOf(container).next();
    expect(stateOf(container).step, DraftStep.choose);

    draftOf(container)
      ..togglePhoto(plain)
      ..next();
    expect(stateOf(container).step, DraftStep.order);

    draftOf(container)
      ..setTitle('Cusco')
      ..back();
    expect(stateOf(container).step, DraftStep.choose);
    expect(stateOf(container).title, 'Cusco');
    expect(stateOf(container).entries, hasLength(1));
  });

  test('generate manda título sin bordes y elementos en orden, y avisa a la '
      'lista y al álbum', () async {
    final container = buildContainer();
    await container.read(albumProvider(albumId).future);
    await container.read(albumMemoriesProvider(albumId).future);
    draftOf(container)
      ..togglePhoto(withText)
      ..toggleText(loose)
      ..setWithText('f1', withText: false)
      ..setTitle('  Cusco  ');
    expect(stateOf(container).canGenerate, isTrue);

    final memory = await draftOf(container).generate();

    expect(memory?.id, 'nuevo');
    final (album, title, items) = memories.generateCalls.single;
    expect((album, title), (albumId, 'Cusco'));
    expect(items, hasLength(2));
    expect(
      items.first,
      isA<PhotoItem>().having((i) => i.withText, 'texto', false),
    );
    expect(
      items.last,
      isA<TextItem>().having((i) => i.descriptionId, 'id', 't1'),
    );
    final list = container.read(albumMemoriesProvider(albumId)).value!;
    expect(list.items.first.id, 'nuevo');
    expect(container.read(albumProvider(albumId)).value?.memoryCount, 3);
  });

  test('sin título no genera', () async {
    final container = buildContainer();
    draftOf(container)
      ..togglePhoto(plain)
      ..setTitle('   ');

    expect(stateOf(container).canGenerate, isFalse);
    expect(await draftOf(container).generate(), isNull);
    expect(memories.generateCalls, isEmpty);
  });

  for (final (code, message) in [
    (ApiErrorCode.tooManyMemories, tooManyMemoriesMessage),
    (ApiErrorCode.albumPermissionDenied, cannotGenerateMessage),
    (ApiErrorCode.notFound, albumGoneMessage),
    (ApiErrorCode.network, AuthMessages.network),
  ]) {
    test(
      'un error ${code.name} se muestra y no se pierde la selección',
      () async {
        memories.onGenerate = (_, _) async => throw ApiError(code);
        final container = buildContainer();
        draftOf(container)
          ..togglePhoto(plain)
          ..setTitle('Cusco');

        expect(await draftOf(container).generate(), isNull);

        expect(stateOf(container).errorMessage, message);
        expect(stateOf(container).isSending, isFalse);
        expect(stateOf(container).entries, hasLength(1));
      },
    );
  }

  test(
    'invalid_memory recarga y quita lo que ya no está o perdió el texto',
    () async {
      final container = buildContainer();
      await container.read(albumPhotosProvider(albumId).future);
      await container.read(albumTextsProvider(albumId).future);
      draftOf(container)
        ..togglePhoto(withText)
        ..togglePhoto(plain)
        ..toggleText(loose)
        ..setTitle('Cusco');
      memories.onGenerate = (_, _) async =>
          throw const ApiError(ApiErrorCode.invalidMemory);
      // Mientras tanto se borró f2, el texto suelto y el texto de f1.
      photos.onPhotos = (_) async =>
          PhotoPage(items: [fakePhoto('f1')], nextCursor: null);
      texts.onList = (_) async =>
          const DescriptionPage(items: [], nextCursor: null);

      await draftOf(container).generate();

      final draft = stateOf(container);
      expect(draft.errorMessage, memoryChangedMessage);
      expect(draft.entries.map((entry) => entry.id), ['f1']);
      expect(draft.type, MemoryType.collage);
    },
  );
}
