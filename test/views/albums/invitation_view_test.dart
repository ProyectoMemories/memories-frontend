import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/auth_repository.dart';
import 'package:memories/repositories/invitations_repository.dart';
import 'package:memories/repositories/users_repository.dart';
import 'package:memories/view_models/albums/invitation_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/theme/app_theme.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/invitations_fakes.dart';
import '../../view_models/auth/session_notifier_test.dart'
    show FakeAuthRepository;
import '../../view_models/users/users_fakes.dart' show FakeUsersRepository;
import '../app_router_test.dart' show FakeSessionNotifier;
import 'album_test_helpers.dart';

void main() {
  const link = '/invitations?token=tok';
  late FakeSessionNotifier session;
  late FakeInvitationsRepository invitations;
  late ProviderContainer container;

  Future<void> open(
    WidgetTester tester, {
    SessionStatus status = SessionStatus.signedIn,
    String location = link,
  }) async {
    session = FakeSessionNotifier(status);
    container = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(() => session),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        invitationsRepositoryProvider.overrideWithValue(invitations),
        usersRepositoryProvider.overrideWithValue(FakeUsersRepository()),
        albumsRepositoryProvider.overrideWithValue(
          FakeAlbumsRepository()
            ..onAlbum = (id) async => fakeAlbum('Viaje a Cusco', id: id),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            theme: buildAppTheme(),
            routerConfig: ref.watch(routerProvider),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }

  String location() => container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .toString();

  setUp(() => invitations = FakeInvitationsRepository());

  testWidgets('con sesión: quién invita, el álbum y el rol', (tester) async {
    await open(tester);

    expect(find.text('Abriste una invitación'), findsOneWidget);
    expect(find.text('Victor Vergara te invitó a su álbum'), findsOneWidget);
    expect(find.text('Viaje a Cusco'), findsOneWidget);
    expect(
      find.textContaining('podrás subir fotos y textos', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Aceptar invitación'), findsOneWidget);
  });

  testWidgets('aceptar lleva al álbum y avisa', (tester) async {
    await open(tester);

    await tapVisible(tester, find.text('Aceptar invitación'));

    expect(invitations.accepted, ['tok']);
    expect(location(), AppRoutes.album('a1'));
    expect(find.text('Ya eres parte de Viaje a Cusco'), findsOneWidget);
  });

  testWidgets('sin sesión: entrar vuelve a la invitación', (tester) async {
    await open(tester, status: SessionStatus.signedOut);

    expect(
      find.text('Entra con la cuenta de ese correo para verla.'),
      findsOne,
    );
    expect(invitations.previewed, isEmpty);
    await tapVisible(tester, find.text('Iniciar sesión'));
    expect(Uri.parse(location()).path, AppRoutes.login);

    session.emit(SessionStatus.signedIn);
    await tester.pumpAndSettle();

    expect(location(), link);
    expect(find.text('Victor Vergara te invitó a su álbum'), findsOneWidget);
  });

  testWidgets('sin sesión: crear cuenta marca la invitación', (tester) async {
    await open(tester, status: SessionStatus.signedOut);

    await tapVisible(tester, find.text('No tengo cuenta: crearla'));

    expect(location(), AppRoutes.register);
    expect(container.read(invitationSignupProvider), isTrue);
  });

  for (final (code, title) in [
    (ApiErrorCode.invitationExpired, 'La invitación venció'),
    (ApiErrorCode.invitationNotFound, 'Esta invitación ya no sirve'),
    (
      ApiErrorCode.invitationForAnotherAccount,
      'Esta invitación es para otro correo',
    ),
  ]) {
    testWidgets('${code.name}: "$title"', (tester) async {
      invitations.onPreview = (_) async => throw ApiError(code);

      await open(tester);

      expect(find.text(title), findsOneWidget);
      expect(find.text('Ir a Inicio'), findsOneWidget);
      expect(
        find.text('Cerrar sesión'),
        code == ApiErrorCode.invitationForAnotherAccount
            ? findsOneWidget
            : findsNothing,
      );
      expect(find.text('Viaje a Cusco'), findsNothing);
    });
  }

  testWidgets('otra cuenta: "Cerrar sesión" deja la invitación abierta', (
    tester,
  ) async {
    invitations.onPreview = (_) async =>
        throw const ApiError(ApiErrorCode.invitationForAnotherAccount);
    await open(tester);

    await tapVisible(tester, find.text('Cerrar sesión'));

    expect(location(), link);
    expect(
      find.text('Entra con la cuenta de ese correo para verla.'),
      findsOne,
    );
  });

  testWidgets('el lector de pantalla oye el nombre del álbum', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);

    expect(find.bySemanticsLabel('Álbum Viaje a Cusco'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('sin token: "ya no sirve"', (tester) async {
    await open(tester, location: '/invitations');

    expect(find.text('Esta invitación ya no sirve'), findsOneWidget);
    expect(invitations.previewed, isEmpty);
  });

  testWidgets('lector: lo que podrá hacer', (tester) async {
    invitations.onPreview = (_) async => fakePreview(role: AlbumRole.viewer);

    await open(tester);

    expect(
      find.textContaining('podrás ver y descargar', findRichText: true),
      findsOneWidget,
    );
  });
}
