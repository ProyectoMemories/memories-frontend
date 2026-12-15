import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/members_repository.dart';
import 'package:memories/view_models/albums/album_members_view_model.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/invitation_text.dart';
import 'package:memories/view_models/albums/leave_album_view_model.dart';
import 'package:memories/view_models/albums/my_albums_view_model.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'members_fakes.dart';

void main() {
  late FakeMembersRepository repository;
  late FakeAlbumsRepository albums;
  late ProviderContainer container;

  AlbumMembersViewModel viewModel() =>
      container.read(albumMembersProvider('a1').notifier);
  List<String>? names() => container
      .read(albumMembersProvider('a1'))
      .value
      ?.map((member) => '${member.firstName}:${member.role.name}')
      .toList();
  String? notice(AlbumNoticePlace place) =>
      container.read(albumNoticeProvider.notifier).take(place);

  setUp(() async {
    repository = FakeMembersRepository();
    albums = FakeAlbumsRepository();
    container = ProviderContainer.test(
      overrides: [
        membersRepositoryProvider.overrideWithValue(repository),
        albumsRepositoryProvider.overrideWithValue(albums),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumMembersProvider('a1'), (_, _) {})
      ..listen(leaveAlbumViewModelProvider, (_, _) {})
      ..listen(myAlbumsProvider, (_, _) {});
    await container.read(albumMembersProvider('a1').future);
  });

  test('isAlbumFull: con 10 personas sí, con 9 no (RN-80)', () {
    expect(isAlbumFull(9), isFalse);
    expect(isAlbumFull(10), isTrue);
  });

  group('AlbumMembersViewModel', () {
    test('carga la lista en el orden de la API', () {
      expect(names(), ['Victor:owner', 'Ana:editor', 'Luis:viewer']);
    });

    test('un 404 es "no disponible"', () async {
      repository.onMembers = (_) async =>
          throw const ApiError(ApiErrorCode.notFound);
      viewModel().reload();
      expect(await container.read(albumMembersProvider('a1').future), isNull);
    });

    test('cambia el rol, reemplaza la fila y avisa', () async {
      await viewModel().changeRole(fakeMember('Ana'), AlbumRole.viewer);

      expect(repository.changed, [('u-Ana', AlbumRole.viewer)]);
      expect(names(), ['Victor:owner', 'Ana:viewer', 'Luis:viewer']);
      expect(notice(AlbumNoticePlace.members), 'Ana Ríos ahora es Lector.');
    });

    test('el mismo rol no llama a la API', () async {
      await viewModel().changeRole(fakeMember('Ana'), AlbumRole.editor);
      expect(repository.changed, isEmpty);
    });

    test('member_not_found recarga la lista y lo avisa', () async {
      repository.onChangeRole = (_, _) async =>
          throw const ApiError(ApiErrorCode.memberNotFound);
      repository.onMembers = (_) async => [fakeOwner];

      await viewModel().changeRole(fakeMember('Ana'), AlbumRole.viewer);
      await container.read(albumMembersProvider('a1').future);

      expect(names(), ['Victor:owner']);
      expect(notice(AlbumNoticePlace.members), memberGoneNotice);
    });

    test('sin conexión deja el aviso de red y no cambia la fila', () async {
      repository.onChangeRole = (_, _) async =>
          throw const ApiError(ApiErrorCode.network);

      await viewModel().changeRole(fakeMember('Ana'), AlbumRole.viewer);

      expect(names(), ['Victor:owner', 'Ana:editor', 'Luis:viewer']);
      expect(notice(AlbumNoticePlace.members), AuthMessages.network);
    });

    test('saca a un miembro, lo quita y avisa', () async {
      expect(await viewModel().remove(fakeMember('Luis')), isNull);

      expect(repository.removed, ['u-Luis']);
      expect(names(), ['Victor:owner', 'Ana:editor']);
      expect(
        notice(AlbumNoticePlace.members),
        'Sacaste a Luis Ríos del álbum.',
      );
    });

    test('si sacar falla devuelve el mensaje y no quita la fila', () async {
      repository.onRemove = (_) async =>
          throw const ApiError(ApiErrorCode.network);

      expect(
        await viewModel().remove(fakeMember('Luis')),
        AuthMessages.network,
      );
      expect(names(), hasLength(3));
    });

    test(
      'si al cambiar el rol el álbum ya no está, queda "no disponible"',
      () async {
        repository.onChangeRole = (_, _) async =>
            throw const ApiError(ApiErrorCode.notFound);

        await viewModel().changeRole(fakeMember('Ana'), AlbumRole.viewer);

        expect(container.read(albumMembersProvider('a1')).value, isNull);
      },
    );

    test('si al sacar el álbum ya no está, queda "no disponible"', () async {
      repository.onRemove = (_) async =>
          throw const ApiError(ApiErrorCode.notFound);

      expect(await viewModel().remove(fakeMember('Luis')), isNull);
      expect(container.read(albumMembersProvider('a1')).value, isNull);
    });
  });

  group('LeaveAlbumViewModel', () {
    final viaje = fakeAlbum('Viaje a Cusco', id: 'a1', role: AlbumRole.viewer);

    LeaveAlbumViewModel leave() =>
        container.read(leaveAlbumViewModelProvider.notifier);

    test('sale, recarga Inicio y avisa allí', () async {
      await container.read(myAlbumsProvider.future);
      final loads = albums.listCalls.length;

      expect(await leave().leave(viaje), isTrue);

      expect(repository.left, ['a1']);
      await container.read(myAlbumsProvider.future);
      expect(albums.listCalls.length, loads + 1);
      expect(notice(AlbumNoticePlace.home), 'Saliste de Viaje a Cusco.');
    });

    test('un 404 cuenta como salir (ya no era miembro)', () async {
      repository.onLeave = (_) async =>
          throw const ApiError(ApiErrorCode.notFound);
      expect(await leave().leave(viaje), isTrue);
    });

    test('sin conexión se queda con el mensaje', () async {
      repository.onLeave = (_) async =>
          throw const ApiError(ApiErrorCode.network);

      expect(await leave().leave(viaje), isFalse);
      expect(
        container.read(leaveAlbumViewModelProvider).errorMessage,
        AuthMessages.network,
      );
    });
  });
}
