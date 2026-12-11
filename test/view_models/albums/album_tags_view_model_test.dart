import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/albums/album_tags_view_model.dart';
import 'package:memories/view_models/albums/album_view_model.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';

void main() {
  late FakeAlbumsRepository repository;
  late ProviderContainer container;
  late ProviderSubscription<AsyncValue<Album?>> albumOpen;
  const lima = AlbumTag('lima', removable: true);
  const promo = AlbumTag('promo2026', removable: false);

  AlbumTagsViewModel viewModel() =>
      container.read(albumTagsViewModelProvider('a1').notifier);
  AlbumTagsState state() => container.read(albumTagsViewModelProvider('a1'));
  Album? album() => container.read(albumProvider('a1')).value;

  setUp(() async {
    repository = FakeAlbumsRepository()
      ..onAlbum = (id) async => fakeAlbum('Viaje', id: id, tags: [lima, promo]);
    container = ProviderContainer.test(
      overrides: [
        albumsRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    albumOpen = container.listen(albumProvider('a1'), (_, _) {});
    container.listen(albumTagsViewModelProvider('a1'), (_, _) {});
    await container.read(albumProvider('a1').future);
  });

  group('add', () {
    test('normaliza, guarda y cambia el álbum sin volver a pedirlo', () async {
      repository.onAddTag = (_, name) async => [
        const AlbumTag('cusco', removable: true),
        lima,
        promo,
      ];

      expect(await viewModel().add('  #Cusco '), TagChange.done);

      expect(repository.addedTags, [('a1', 'cusco')]);
      expect(album()!.tags.map((tag) => tag.name), [
        'cusco',
        'lima',
        'promo2026',
      ]);
      expect(repository.albumCalls, ['a1']);
      expect(state().isSending, isFalse);
      expect(state().hasFieldErrors, isFalse);
    });

    test('inválida: error en el campo y no llama a la API', () async {
      expect(await viewModel().add('machu picchu'), TagChange.failed);

      expect(repository.addedTags, isEmpty);
      expect(state().errors, {AlbumTagsField.name: invalidTagMessage});
    });

    test('422 invalid_tag de la API va al campo', () async {
      repository.onAddTag = (_, _) async =>
          throw const ApiError(ApiErrorCode.invalidTag);

      expect(await viewModel().add('raro'), TagChange.failed);
      expect(state().errors, {AlbumTagsField.name: invalidTagMessage});
    });

    group('con 10 etiquetas (RN-75)', () {
      final ten = [
        for (var i = 0; i < 10; i++) AlbumTag('t$i', removable: true),
      ];
      setUp(() => container.read(albumProvider('a1').notifier).setTags(ten));

      test('una nueva no llama a la API y avisa el tope', () async {
        expect(await viewModel().add('otra'), TagChange.failed);

        expect(repository.addedTags, isEmpty);
        expect(state().errors, {AlbumTagsField.name: tooManyTagsMessage});
      });

      test('una que ya tiene sí se manda', () async {
        repository.onAddTag = (_, _) async => ten;

        expect(await viewModel().add('#T3'), TagChange.done);
        expect(repository.addedTags, [('a1', 't3')]);
      });
    });

    test('422 too_many_tags: va al campo y recarga el álbum', () async {
      repository.onAddTag = (_, _) async =>
          throw const ApiError(ApiErrorCode.tooManyTags);

      expect(await viewModel().add('otra'), TagChange.failed);
      await container.read(albumProvider('a1').future);

      expect(state().errors, {AlbumTagsField.name: tooManyTagsMessage});
      expect(repository.albumCalls, ['a1', 'a1']);
    });

    test('sin conexión: mensaje general y las etiquetas no cambian', () async {
      repository.onAddTag = (_, _) async =>
          throw const ApiError(ApiErrorCode.network);

      expect(await viewModel().add('cusco'), TagChange.failed);
      expect(state().errorMessage, AuthMessages.network);
      expect(album()!.tags, [lima, promo]);
    });
  });

  group('remove', () {
    test('quita la etiqueta del álbum y marca cuál se quita', () async {
      final pending = viewModel().remove('lima');
      expect(state().removing, 'lima');

      expect(await pending, TagChange.done);
      expect(repository.removedTags, [('a1', 'lima')]);
      expect(album()!.tags, [promo]);
      expect(state().removing, isNull);
    });

    test('403: avisa que el rol cambió y recarga el álbum', () async {
      repository.onRemoveTag = (_, _) async =>
          throw const ApiError(ApiErrorCode.albumPermissionDenied);

      expect(await viewModel().remove('lima'), TagChange.failed);
      expect(state().errorMessage, tagRoleChangedMessage);
      await container.read(albumProvider('a1').future);
      expect(repository.albumCalls, ['a1', 'a1']);
    });

    test('404: el álbum queda "no disponible" y la hoja se cierra', () async {
      repository.onRemoveTag = (_, _) async =>
          throw const ApiError(ApiErrorCode.notFound);
      repository.onAlbum = (_) async =>
          throw const ApiError(ApiErrorCode.notFound);

      expect(await viewModel().remove('lima'), TagChange.gone);
      expect(await container.read(albumProvider('a1').future), isNull);
    });
  });

  test('si el álbum se cierra a mitad, la respuesta no rompe nada', () async {
    final pending = Completer<List<AlbumTag>>();
    repository.onAddTag = (_, _) => pending.future;
    final adding = viewModel().add('cusco');

    // La persona vuelve a Inicio: el álbum se libera (autoDispose).
    albumOpen.close();
    await container.pump();
    expect(container.exists(albumProvider('a1')), isFalse);
    pending.complete([const AlbumTag('cusco', removable: true)]);

    expect(await adding, TagChange.done);
  });

  test('no manda otra mientras una está en curso', () async {
    final first = viewModel().add('cusco');
    expect(await viewModel().remove('lima'), TagChange.failed);
    await first;
    expect(repository.removedTags, isEmpty);
  });
}
