import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/users_repository.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/views/app_router.dart';

import '../view_models/users/users_fakes.dart' show FakeUsersRepository;

/// SessionNotifier con el estado que pida el test, sin tocar la API.
class FakeSessionNotifier extends SessionNotifier {
  FakeSessionNotifier(this._initial);

  final SessionStatus _initial;

  @override
  SessionStatus build() => _initial;

  void emit(SessionStatus status) => state = status;
}

void main() {
  test('rutas de los recuerdos (M1, design §4)', () {
    expect(AppRoutes.album('a1'), '/albums/a1');
    expect(AppRoutes.album('a1', memories: true), '/albums/a1?tab=recuerdos');
    expect(AppRoutes.newMemory('a1'), '/albums/a1/memories/new');
    expect(AppRoutes.memory('a1', 'm1'), '/albums/a1/memories/m1');
  });

  group('redirectFor', () {
    String? go(SessionStatus status, String location) =>
        redirectFor(status, Uri.parse(location));

    test(
      'comprobando: espera en la pantalla de carga y recuerda el destino',
      () {
        expect(go(SessionStatus.checking, '/'), isNull);
        expect(go(SessionStatus.checking, '/profile'), '/?from=%2Fprofile');
      },
    );

    test('sin sesión: solo rutas de auth; lo demás va a /login', () {
      expect(go(SessionStatus.signedOut, '/home'), AppRoutes.login);
      expect(go(SessionStatus.signedOut, '/profile'), AppRoutes.login);
      expect(go(SessionStatus.signedOut, '/login'), isNull);
    });

    test('con sesión: las rutas de auth llevan a /home', () {
      expect(go(SessionStatus.signedIn, '/login'), AppRoutes.home);
      expect(go(SessionStatus.signedIn, '/register'), AppRoutes.home);
      expect(go(SessionStatus.signedIn, '/check-email'), AppRoutes.home);
      expect(go(SessionStatus.signedIn, '/home'), isNull);
      expect(go(SessionStatus.signedIn, '/profile'), isNull);
    });

    test('al terminar de comprobar, sigue al destino que recordó', () {
      expect(go(SessionStatus.signedIn, '/?from=%2Fprofile'), '/profile');
      expect(go(SessionStatus.signedIn, '/'), AppRoutes.home);
      expect(go(SessionStatus.signedOut, '/'), AppRoutes.login);
      // Sin sesión, un destino privado no sirve: va a iniciar sesión.
      expect(go(SessionStatus.signedOut, '/?from=%2Fprofile'), AppRoutes.login);
    });

    test('la invitación se abre con o sin sesión (albums §10.4)', () {
      const link = '/invitations?token=abc';
      expect(go(SessionStatus.signedIn, link), isNull);
      expect(go(SessionStatus.signedOut, link), isNull);
      expect(
        go(SessionStatus.signedIn, '/?from=${Uri.encodeComponent(link)}'),
        link,
      );
      expect(
        go(SessionStatus.signedOut, '/?from=${Uri.encodeComponent(link)}'),
        link,
      );
    });

    test('al entrar desde /login?from= vuelve a la invitación', () {
      const link = '/invitations?token=abc';
      final login = loginReturningTo(Uri.parse(link));
      expect(go(SessionStatus.signedOut, login), isNull);
      expect(go(SessionStatus.signedIn, login), link);
      // Otro sitio o una ruta de auth: Inicio, como siempre.
      for (final from in [
        'https://otro.sitio/x',
        '//otro.sitio/x',
        '/register',
        '/',
        '/login?from=%2Finvitations%3Ftoken%3Dabc',
      ]) {
        final other = '/login?from=${Uri.encodeComponent(from)}';
        expect(go(SessionStatus.signedIn, other), AppRoutes.home);
      }
      expect(
        go(SessionStatus.signedIn, '/login?from=%2Falbums%2Fa1'),
        '/albums/a1',
      );
    });

    test('el enlace de verificación se abre con o sin sesión (design §7)', () {
      expect(go(SessionStatus.signedIn, '/verify-email?token=abc'), isNull);
      expect(go(SessionStatus.signedOut, '/verify-email?token=abc'), isNull);
      // Al abrir la app desde el enlace, sigue al enlace al terminar de
      // comprobar la sesión, con o sin sesión.
      const fromLink = '/?from=%2Fverify-email%3Ftoken%3Dabc';
      expect(go(SessionStatus.signedIn, fromLink), '/verify-email?token=abc');
      expect(go(SessionStatus.signedOut, fromLink), '/verify-email?token=abc');
    });

    test('el enlace de contraseña nueva se abre con o sin sesión (D80)', () {
      expect(go(SessionStatus.signedIn, '/reset-password?token=abc'), isNull);
      expect(go(SessionStatus.signedOut, '/reset-password?token=abc'), isNull);
      const fromLink = '/?from=%2Freset-password%3Ftoken%3Dabc';
      expect(go(SessionStatus.signedIn, fromLink), '/reset-password?token=abc');
      expect(
        go(SessionStatus.signedOut, fromLink),
        '/reset-password?token=abc',
      );
      // Recupera tu contraseña sigue siendo solo sin sesión.
      expect(go(SessionStatus.signedIn, '/forgot-password'), AppRoutes.home);
    });

    test(
      'Android en frío: el enlace completo del correo no se pierde (D65)',
      () {
        // Así llega el enlace cuando abre la app cerrada: con sitio y puerto.
        const link = 'http://localhost:3000/verify-email?token=abc';
        final waiting = go(SessionStatus.checking, link);
        expect(waiting, '/?from=%2Fverify-email%3Ftoken%3Dabc');

        expect(
          go(SessionStatus.signedOut, waiting!),
          '/verify-email?token=abc',
        );
        expect(go(SessionStatus.signedIn, waiting), '/verify-email?token=abc');
        expect(
          go(
            SessionStatus.signedOut,
            go(
              SessionStatus.checking,
              'http://localhost:3000/reset-password?token=x',
            )!,
          ),
          '/reset-password?token=x',
        );
      },
    );

    test('en frío, un enlace de otro sitio solo da la ruta interna', () {
      // Otra app puede abrir MainActivity con cualquier enlace: se queda la
      // ruta y se aplican las reglas de sesión de siempre.
      final waiting = go(SessionStatus.checking, 'https://otro.sitio/profile');
      expect(waiting, '/?from=%2Fprofile');
      expect(go(SessionStatus.signedOut, waiting!), AppRoutes.login);
    });

    test('la política se abre con o sin sesión, también en frío', () {
      expect(go(SessionStatus.signedIn, '/privacy'), isNull);
      expect(go(SessionStatus.signedOut, '/privacy'), isNull);
      final waiting = go(SessionStatus.checking, '/privacy');
      expect(waiting, '/?from=%2Fprivacy');
      expect(go(SessionStatus.signedOut, waiting!), AppRoutes.privacy);
      expect(go(SessionStatus.signedIn, waiting), AppRoutes.privacy);
    });

    test('un destino que apunta a la carga se ignora (sin bucles)', () {
      expect(
        go(SessionStatus.signedIn, '/?from=%2F%3Ffrom%3D%252Fprofile'),
        AppRoutes.home,
      );
    });

    test('un destino recordado de otro sitio se ignora', () {
      expect(
        go(SessionStatus.signedIn, '/?from=https%3A%2F%2Fotro.sitio%2Fx'),
        AppRoutes.home,
      );
    });
  });

  group('routerProvider', () {
    late FakeSessionNotifier session;

    Future<ProviderContainer> pumpRouter(
      WidgetTester tester,
      SessionStatus initial,
    ) async {
      session = FakeSessionNotifier(initial);
      final container = ProviderContainer(
        overrides: [
          sessionProvider.overrideWith(() => session),
          // Con sesión, Inicio pide el perfil: sin esto saldría a la red.
          usersRepositoryProvider.overrideWithValue(FakeUsersRepository()),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) =>
                MaterialApp.router(routerConfig: ref.watch(routerProvider)),
          ),
        ),
      );
      // La rueda de carga gira sin parar: con ella, pumpAndSettle no termina.
      if (initial == SessionStatus.checking) {
        await tester.pump();
      } else {
        await tester.pumpAndSettle();
      }
      return container;
    }

    String location(ProviderContainer container) => container
        .read(routerProvider)
        .routerDelegate
        .currentConfiguration
        .uri
        .toString();

    testWidgets('mientras comprueba muestra la carga y luego el login', (
      tester,
    ) async {
      final container = await pumpRouter(tester, SessionStatus.checking);
      expect(location(container), AppRoutes.splash);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      session.emit(SessionStatus.signedOut);
      await tester.pumpAndSettle();

      expect(location(container), AppRoutes.login);
    });

    testWidgets('al iniciar sesión pasa a Inicio y al salir vuelve al login', (
      tester,
    ) async {
      final container = await pumpRouter(tester, SessionStatus.signedOut);

      session.emit(SessionStatus.signedIn);
      await tester.pumpAndSettle();
      expect(location(container), AppRoutes.home);

      session.emit(SessionStatus.signedOut);
      await tester.pumpAndSettle();
      expect(location(container), AppRoutes.login);
    });

    testWidgets('una ruta que no existe muestra "no encontrado" en español', (
      tester,
    ) async {
      final container = await pumpRouter(tester, SessionStatus.signedIn);

      container.read(routerProvider).go('/no-existe');
      await tester.pumpAndSettle();

      expect(find.text('No encontramos esta página.'), findsOneWidget);
      expect(find.text('Ir a Inicio'), findsOneWidget);
    });

    testWidgets('con sesión, ir a /login lleva a Inicio', (tester) async {
      final container = await pumpRouter(tester, SessionStatus.signedIn);

      container.read(routerProvider).go(AppRoutes.login);
      await tester.pumpAndSettle();

      expect(location(container), AppRoutes.home);
    });
  });
}
