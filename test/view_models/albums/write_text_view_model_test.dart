import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide Description;
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/descriptions_repository.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_photos_view_model.dart';
import 'package:memories/view_models/albums/album_texts_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/albums/write_text_view_model.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'photos_fakes.dart';
import 'texts_fakes.dart';

const albumId = 'a1';

void main() {
  late FakeDescriptionsRepository texts;
  late FakePhotosRepository photos;
  late FakeAlbumsRepository albums;
  final photo = fakePhoto('f1');

  // Como en la app: el álbum, sus textos y sus fotos están abiertos debajo.
  Future<ProviderContainer> buildContainer(
    WriteTextTarget target, {
    bool textsOpen = true,
  }) async {
    final container = ProviderContainer.test(
      overrides: [
        descriptionsRepositoryProvider.overrideWithValue(texts),
        photosRepositoryProvider.overrideWithValue(photos),
        albumsRepositoryProvider.overrideWithValue(albums),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumProvider(albumId), (_, _) {})
      ..listen(albumPhotosProvider(albumId), (_, _) {})
      ..listen(writeTextProvider(target), (_, _) {});
    await container.read(albumProvider(albumId).future);
    if (textsOpen) {
      container.listen(albumTextsProvider(albumId), (_, _) {});
      await container.read(albumTextsProvider(albumId).future);
    }
    await container.read(albumPhotosProvider(albumId).future);
    return container;
  }

  WriteTextViewModel vm(ProviderContainer c, WriteTextTarget target) =>
      c.read(writeTextProvider(target).notifier);

  WriteTextState stateOf(ProviderContainer c, WriteTextTarget target) =>
      c.read(writeTextProvider(target));

  String? notice(ProviderContainer c, AlbumNoticePlace place) =>
      c.read(albumNoticeProvider.notifier).take(place);

  List<String> textIds(ProviderContainer c) => [
    for (final text in c.read(albumTextsProvider(albumId)).value!.items)
      text.id,
  ];

  int textCount(ProviderContainer c) =>
      c.read(albumProvider(albumId)).value!.standaloneTextCount;

  setUp(() {
    texts = FakeDescriptionsRepository();
    photos = FakePhotosRepository()
      ..onPhotos = (_) async => PhotoPage(items: [photo], nextCursor: null);
    albums = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, textCount: 2);
  });

  group('estado', () {
    const target = NewStandaloneText(albumId);

    test('vacío o solo espacios no se puede guardar', () async {
      final c = await buildContainer(target);
      expect(stateOf(c, target).canSave, isFalse);

      vm(c, target).setText('   ');
      expect(stateOf(c, target).canSave, isFalse);

      vm(c, target).setText('Hola');
      expect(stateOf(c, target).canSave, isTrue);
      expect(stateOf(c, target).isDirty, isTrue);
    });

    test('al corregir, igual que antes no se puede guardar', () async {
      final target = EditStandaloneText(albumId, fakeText('t1', text: 'Hola'));
      final c = await buildContainer(target);

      expect(stateOf(c, target).text, 'Hola');
      vm(c, target).setText('Hola  ');
      expect(stateOf(c, target).canSave, isFalse);
      expect(stateOf(c, target).isDirty, isFalse);
    });

    test('más de 2000 no se puede guardar', () async {
      final c = await buildContainer(target);
      vm(c, target).setText('a' * 2001);
      expect(stateOf(c, target).canSave, isFalse);
    });
  });

  group('texto suelto nuevo', () {
    const target = NewStandaloneText(albumId);

    test(
      'manda el texto sin los bordes; va al final y suma al conteo',
      () async {
        final c = await buildContainer(target);
        vm(c, target).setText('  Hola  ');

        expect(await vm(c, target).save(), isTrue);

        expect(texts.writeCalls, [(albumId, 'Hola')]);
        expect(textIds(c), ['t2', 't1', 'nuevo']);
        expect(textCount(c), 3);
        expect(notice(c, AlbumNoticePlace.album), textSavedInAlbumNotice);
      },
    );

    test('sin textos a la vista no pide la lista: solo suma', () async {
      final c = await buildContainer(target, textsOpen: false);
      vm(c, target).setText('Hola');

      expect(await vm(c, target).save(), isTrue);

      expect(texts.listCalls, isEmpty);
      expect(textCount(c), 3);
    });

    test('mientras guarda no se puede tocar otra vez', () async {
      final reply = Completer<Description>();
      texts.onWrite = (_) => reply.future;
      final c = await buildContainer(target);
      vm(c, target).setText('Hola');

      final first = vm(c, target).save();
      expect(stateOf(c, target).status.isSending, isTrue);
      expect(await vm(c, target).save(), isFalse);
      reply.complete(fakeText('nuevo'));
      await first;

      expect(texts.writeCalls, hasLength(1));
    });

    test('invalid_description va al campo', () async {
      texts.onWrite = (_) async =>
          throw const ApiError(ApiErrorCode.invalidDescription);
      final c = await buildContainer(target);
      vm(c, target).setText('Hola');

      expect(await vm(c, target).save(), isFalse);

      expect(
        stateOf(c, target).status.errors[WriteTextField.text],
        invalidTextMessage,
      );
      expect(stateOf(c, target).text, 'Hola');
    });

    test('403: no puede escribir y el álbum se recarga', () async {
      texts.onWrite = (_) async =>
          throw const ApiError(ApiErrorCode.albumPermissionDenied);
      final c = await buildContainer(target);
      vm(c, target).setText('Hola');

      expect(await vm(c, target).save(), isFalse);

      expect(stateOf(c, target).status.errorMessage, cannotWriteMessage);
      await c.read(albumProvider(albumId).future);
      expect(albums.albumCalls, hasLength(2));
    });

    test('sin conexión: mensaje general y lo escrito queda', () async {
      texts.onWrite = (_) async => throw const ApiError(ApiErrorCode.network);
      final c = await buildContainer(target);
      vm(c, target).setText('Hola');

      expect(await vm(c, target).save(), isFalse);

      expect(
        stateOf(c, target).status.errorMessage,
        AuthMessages.general(const ApiError(ApiErrorCode.network)),
      );
      expect(stateOf(c, target).text, 'Hola');
    });

    test('404: el álbum ya no está y se recarga', () async {
      texts.onWrite = (_) async => throw const ApiError(ApiErrorCode.notFound);
      final c = await buildContainer(target);
      vm(c, target).setText('Hola');

      expect(await vm(c, target).save(), isTrue);

      await c.read(albumProvider(albumId).future);
      expect(albums.albumCalls, hasLength(2));
    });
  });

  group('corregir un texto suelto', () {
    final target = EditStandaloneText(albumId, fakeText('t1', text: 'Hola'));

    test('manda PATCH y lo deja en su lugar, sin cambiar el conteo', () async {
      final c = await buildContainer(target);
      vm(c, target).setText('Hola de nuevo');

      expect(await vm(c, target).save(), isTrue);

      expect(texts.changeCalls, [(albumId, 't1', 'Hola de nuevo')]);
      final items = c.read(albumTextsProvider(albumId)).value!.items;
      expect(items.map((text) => text.id), ['t2', 't1']);
      expect(items.last.text, 'Hola de nuevo');
      expect(textCount(c), 2);
      expect(notice(c, AlbumNoticePlace.album), textChangedNotice);
    });

    test('404: ese texto ya no está y la lista se recarga', () async {
      texts.onChange = (_, _) async =>
          throw const ApiError(ApiErrorCode.notFound);
      final c = await buildContainer(target);
      vm(c, target).setText('Otro');

      expect(await vm(c, target).save(), isTrue);

      expect(notice(c, AlbumNoticePlace.album), textGoneNotice);
      await c.read(albumTextsProvider(albumId).future);
      expect(texts.listCalls, hasLength(2));
      // El conteo del título también se pide otra vez.
      await c.read(albumProvider(albumId).future);
      expect(albums.albumCalls, hasLength(2));
    });

    test('403: ya no puede escribir y el álbum se recarga', () async {
      texts.onChange = (_, _) async =>
          throw const ApiError(ApiErrorCode.albumPermissionDenied);
      final c = await buildContainer(target);
      vm(c, target).setText('Otro');

      expect(await vm(c, target).save(), isFalse);

      expect(stateOf(c, target).status.errorMessage, cannotWriteMessage);
      await c.read(albumProvider(albumId).future);
      expect(albums.albumCalls, hasLength(2));
    });
  });

  group('texto de una foto', () {
    test('sin texto: PUT y la foto queda con él', () async {
      final target = TextOnPhoto(albumId, photo);
      final c = await buildContainer(target);
      vm(c, target).setText('Ahí');

      expect(await vm(c, target).save(), isTrue);

      expect(texts.setOnPhotoCalls, [(albumId, 'f1', 'Ahí')]);
      final saved = c.read(albumPhotosProvider(albumId)).value!.items.single;
      expect(saved.description?.text, 'Ahí');
      expect(textCount(c), 2);
      expect(notice(c, AlbumNoticePlace.photo), textSavedOnPhotoNotice);
    });

    test('con texto: también PUT, y el aviso es "corregido"', () async {
      final withText = fakePhoto(
        'f1',
        description: fakeText('d1', text: 'Antes', photoId: 'f1'),
      );
      final target = TextOnPhoto(albumId, withText);
      final c = await buildContainer(target);
      expect(stateOf(c, target).text, 'Antes');
      vm(c, target).setText('Después');

      expect(await vm(c, target).save(), isTrue);

      expect(texts.setOnPhotoCalls.single.$3, 'Después');
      expect(notice(c, AlbumNoticePlace.photo), textChangedNotice);
    });

    test('404: la foto ya no está y la lista se recarga', () async {
      texts.onSetOnPhoto = (_, _) async =>
          throw const ApiError(ApiErrorCode.notFound);
      final target = TextOnPhoto(albumId, photo);
      final c = await buildContainer(target);
      vm(c, target).setText('Ahí');

      expect(await vm(c, target).save(), isTrue);

      expect(notice(c, AlbumNoticePlace.photo), photoGoneNotice);
      await c.read(albumPhotosProvider(albumId).future);
      expect(photos.photoCalls, hasLength(2));
    });

    test('403: ya no puede escribir y lo escrito queda', () async {
      texts.onSetOnPhoto = (_, _) async =>
          throw const ApiError(ApiErrorCode.albumPermissionDenied);
      final target = TextOnPhoto(albumId, photo);
      final c = await buildContainer(target);
      vm(c, target).setText('Ahí');

      expect(await vm(c, target).save(), isFalse);

      expect(stateOf(c, target).status.errorMessage, cannotWriteMessage);
      expect(stateOf(c, target).text, 'Ahí');
    });
  });
}
