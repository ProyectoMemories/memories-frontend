import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/invitations_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/invitation_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'invitations_fakes.dart';

void main() {
  late FakeInvitationsRepository repository;

  ProviderContainer build({SessionStatus session = SessionStatus.signedIn}) {
    final container = ProviderContainer.test(
      overrides: [
        invitationsRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(() => FakeSessionNotifier(session)),
      ],
    );
    container.listen(invitationViewModelProvider('tok'), (_, _) {});
    return container;
  }

  Future<InvitationState> load(ProviderContainer container, [String? token]) =>
      container.read(invitationViewModelProvider(token ?? 'tok').future);

  setUp(() => repository = FakeInvitationsRepository());

  test('con sesión muestra la vista previa', () async {
    final state = await load(build());

    expect(state, isA<InvitationReady>());
    expect((state as InvitationReady).preview.albumName, 'Viaje a Cusco');
    expect(repository.previewed, ['tok']);
  });

  test('sin sesión no llama a la API', () async {
    final state = await load(build(session: SessionStatus.signedOut));

    expect(state, isA<InvitationSignedOut>());
    expect(repository.previewed, isEmpty);
  });

  test('sin token es "ya no sirve"', () async {
    final container = build();
    container.listen(invitationViewModelProvider(''), (_, _) {});

    final state = await load(container, '');

    expect((state as InvitationProblem).kind, InvitationProblemKind.notFound);
  });

  for (final (code, kind) in [
    (ApiErrorCode.invitationExpired, InvitationProblemKind.expired),
    (ApiErrorCode.invitationNotFound, InvitationProblemKind.notFound),
    (
      ApiErrorCode.invitationForAnotherAccount,
      InvitationProblemKind.otherAccount,
    ),
  ]) {
    test('${code.name} al abrir', () async {
      repository.onPreview = (_) async => throw ApiError(code);

      final state = await load(build());

      expect((state as InvitationProblem).kind, kind);
    });
  }

  test('sin conexión al abrir queda como error y se reintenta', () async {
    repository.onPreview = (_) async =>
        throw const ApiError(ApiErrorCode.network);
    final container = build();
    await expectLater(load(container), throwsA(isA<ApiError>()));

    repository.onPreview = (_) async => fakePreview();
    container.read(invitationViewModelProvider('tok').notifier).retry();

    expect(await load(container), isA<InvitationReady>());
  });

  test('aceptar deja el aviso y el álbum', () async {
    final container = build();
    await load(container);

    await container.read(invitationViewModelProvider('tok').notifier).accept();

    final state = container.read(invitationViewModelProvider('tok')).value;
    expect((state as InvitationAccepted).joined.albumId, 'a1');
    expect(repository.accepted, ['tok']);
    expect(
      container.read(albumNoticeProvider.notifier).take(AlbumNoticePlace.album),
      'Ya eres parte de Viaje a Cusco',
    );
  });

  test('aceptar dos veces seguidas llama una sola vez', () async {
    final container = build();
    await load(container);
    final viewModel = container.read(
      invitationViewModelProvider('tok').notifier,
    );

    await Future.wait([viewModel.accept(), viewModel.accept()]);

    expect(repository.accepted, ['tok']);
  });

  test('aceptar cuando ya venció pasa a ese mensaje', () async {
    repository.onAccept = (_) async =>
        throw const ApiError(ApiErrorCode.invitationExpired);
    final container = build();
    await load(container);

    await container.read(invitationViewModelProvider('tok').notifier).accept();

    final state = container.read(invitationViewModelProvider('tok')).value;
    expect((state as InvitationProblem).kind, InvitationProblemKind.expired);
  });

  test('aceptar sin conexión deja la invitación y el error', () async {
    repository.onAccept = (_) async =>
        throw const ApiError(ApiErrorCode.network);
    final container = build();
    await load(container);

    await container.read(invitationViewModelProvider('tok').notifier).accept();

    final state = container.read(invitationViewModelProvider('tok')).value;
    expect(state, isA<InvitationReady>());
    expect((state as InvitationReady).errorMessage, isNotNull);
    expect(state.isAccepting, isFalse);
  });
}
