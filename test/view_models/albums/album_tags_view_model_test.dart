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
    container
      ..listen(albumProvider('a1'), (_, _) {})
      ..listen(albumTagsViewModelProvider('a1'), (_, _) {});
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

  test('no manda otra mientras una está en curso', () async {
    final first = viewModel().add('cusco');
    expect(await viewModel().remove('lima'), TagChange.failed);
    await first;
    expect(repository.removedTags, isEmpty);
  });
}
