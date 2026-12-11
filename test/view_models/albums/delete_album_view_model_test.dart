import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/delete_album_view_model.dart';
import 'package:memories/view_models/albums/my_albums_view_model.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';

void main() {
  late FakeAlbumsRepository repository;
  late ProviderContainer container;
  final viaje = fakeAlbum('Viaje de promoción', id: 'a1');

  DeleteAlbumViewModel viewModel() =>
      container.read(deleteAlbumViewModelProvider.notifier);

  setUp(() {
    repository = FakeAlbumsRepository();
    container = ProviderContainer.test(
      overrides: [
        albumsRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(deleteAlbumViewModelProvider, (_, _) {})
      ..listen(myAlbumsProvider, (_, _) {});
  });

  test('confirmsAlbumName: sin mayúsculas ni espacios a los lados', () {
    expect(
      confirmsAlbumName(' viaje de PROMOCIÓN ', 'Viaje de promoción'),
      isTrue,
    );
    expect(confirmsAlbumName('Viaje', 'Viaje de promoción'), isFalse);
    expect(confirmsAlbumName('', 'Viaje de promoción'), isFalse);
  });

  test('borra, avisa en Inicio y recarga la lista', () async {
    await container.read(myAlbumsProvider.future);

    expect(await viewModel().delete(viaje), isTrue);

    expect(repository.deletes, ['a1']);
    expect(
      container.read(albumNoticeProvider.notifier).take(AlbumNoticePlace.home),
      albumDeletedNotice,
    );
    await container.read(myAlbumsProvider.future);
    expect(repository.listCalls, [null, null]);
  });

  test('no vuelve a pedir el álbum borrado', () async {
    expect(await viewModel().delete(viaje), isTrue);
    await container.read(myAlbumsProvider.future);

    expect(repository.albumCalls, isEmpty);
  });

  test('sin conexión: el mensaje de siempre y la hoja sigue', () async {
    repository.onDelete = (_) async =>
        throw const ApiError(ApiErrorCode.network);

    expect(await viewModel().delete(viaje), isFalse);
    expect(
      container.read(deleteAlbumViewModelProvider).errorMessage,
      AuthMessages.network,
    );
  });

  test('otro error: "No pudimos borrar el álbum."', () async {
    repository.onDelete = (_) async =>
        throw const ApiError(ApiErrorCode.unknown);

    expect(await viewModel().delete(viaje), isFalse);
    expect(
      container.read(deleteAlbumViewModelProvider).errorMessage,
      'No pudimos borrar el álbum. Inténtalo de nuevo.',
    );
  });
}
