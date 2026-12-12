import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/invitations_repository.dart';
import 'package:memories/view_models/albums/album_invitations_view_model.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/invite_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'invitations_fakes.dart';

void main() {
  late FakeInvitationsRepository repository;
  late ProviderContainer container;

  InviteViewModel viewModel() =>
      container.read(inviteViewModelProvider('a1').notifier);
  InviteState state() => container.read(inviteViewModelProvider('a1'));
  List<Invitation>? pending() =>
      container.read(albumInvitationsProvider('a1')).value;
  String? notice() => container
      .read(albumNoticeProvider.notifier)
      .take(AlbumNoticePlace.members);

  setUp(() async {
    repository = FakeInvitationsRepository();
    container = ProviderContainer.test(
      overrides: [
        invitationsRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container.listen(albumInvitationsProvider('a1'), (_, _) {});
    container.listen(inviteViewModelProvider('a1'), (_, _) {});
    await container.read(albumInvitationsProvider('a1').future);
  });

  group('InviteViewModel', () {
    test('envía con el rol elegido, suma la fila y deja el aviso', () async {
      viewModel().setRole(AlbumRole.viewer);

      expect(await viewModel().send(' luis@correo.com '), isTrue);

      expect(repository.invited, [('a1', 'luis@correo.com', AlbumRole.viewer)]);
      expect(pending()!.map((item) => item.email), [
        'luis@correo.com',
        'ana@correo.com',
      ]);
      expect(notice(), invitationSentNotice);
      expect(state().isSending, isFalse);
    });

    test('reinvitar a una pendiente reemplaza su fila (RN-77)', () async {
      await viewModel().send('ana@correo.com');

      expect(pending()!.map((item) => item.id), ['nueva']);
    });

    test('correo vacío o mal escrito no llama a la API', () async {
      expect(await viewModel().send('  '), isFalse);
      expect(state().errors, {
        InviteField.email: 'Escribe el correo de la persona.',
      });
      expect(await viewModel().send('ana@'), isFalse);
      expect(state().errors, {InviteField.email: 'Escribe un correo válido.'});
      expect(repository.invited, isEmpty);
    });

    for (final (code, message) in [
      (ApiErrorCode.alreadyMember, alreadyMemberMessage),
      (ApiErrorCode.cannotInviteYourself, cannotInviteYourselfMessage),
      (ApiErrorCode.albumFull, albumFullMessage),
    ]) {
      test('${code.name} va al campo del correo', () async {
        repository.onInvite = (_, _, _) async => throw ApiError(code);

        expect(await viewModel().send('luis@correo.com'), isFalse);

        expect(state().errors, {InviteField.email: message});
        expect(pending()!.length, 1);
        expect(notice(), isNull);
      });
    }

    test('429 dice cuánto esperar y no es de un campo', () async {
      repository.onInvite = (_, _, _) async => throw const ApiError(
        ApiErrorCode.tooManyRequests,
        retryAfter: Duration(seconds: 30),
      );

      await viewModel().send('luis@correo.com');

      expect(
        state().errorMessage,
        'Demasiados intentos. Prueba en 30 segundos.',
      );
      expect(state().hasFieldErrors, isFalse);
    });

    test('el álbum ya no es mío', () async {
      repository.onInvite = (_, _, _) async =>
          throw const ApiError(ApiErrorCode.albumPermissionDenied);

      await viewModel().send('luis@correo.com');

      expect(state().errorMessage, albumGoneMessage);
    });
  });

  group('AlbumInvitationsViewModel', () {
    test('anular quita la fila y deja el aviso', () async {
      final error = await container
          .read(albumInvitationsProvider('a1').notifier)
          .revoke('inv-ana@correo.com');

      expect(error, isNull);
      expect(repository.revoked, ['inv-ana@correo.com']);
      expect(pending(), isEmpty);
      expect(notice(), invitationRevokedNotice);
    });

    test('anular sin conexión devuelve el mensaje y deja la fila', () async {
      repository.onRevoke = (_, _) async =>
          throw const ApiError(ApiErrorCode.network);

      final error = await container
          .read(albumInvitationsProvider('a1').notifier)
          .revoke('inv-ana@correo.com');

      expect(error, isNotNull);
      expect(pending()!.length, 1);
    });

    test('404 al cargar es "no disponible"', () async {
      repository.onPending = (_) async =>
          throw const ApiError(ApiErrorCode.notFound);
      container.read(albumInvitationsProvider('a1').notifier).reload();

      expect(
        await container.read(albumInvitationsProvider('a1').future),
        isNull,
      );
    });
  });
}
