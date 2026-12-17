import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/users_repository.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/home_view.dart';

import '../view_models/users/users_fakes.dart';
import 'signed_in_app.dart';

/// El saludo sin nombre, sea la hora que sea.
final greetingAlone = RegExp(r'^Buen(os días|as tardes|as noches)$');

void main() {
  group('greetingFor', () {
    test('saluda según la hora del día', () {
      expect(greetingFor(DateTime(2026, 11, 26, 6)), 'Buenos días');
      expect(greetingFor(DateTime(2026, 11, 26, 11, 59)), 'Buenos días');
      expect(greetingFor(DateTime(2026, 11, 26, 12)), 'Buenas tardes');
      expect(greetingFor(DateTime(2026, 11, 26, 18, 59)), 'Buenas tardes');
      expect(greetingFor(DateTime(2026, 11, 26, 19)), 'Buenas noches');
      expect(greetingFor(DateTime(2026, 11, 26, 2)), 'Buenas noches');
    });
  });

  testWidgets('Inicio muestra el título y la barra inferior', (tester) async {
    final app = await SignedInApp.pump(tester);

    expect(app.location, AppRoutes.home);
    expect(find.text('Tus álbumes'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Álbum'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
  });

  testWidgets('en PC la lista ocupa la ventana y el contenido 720 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await SignedInApp.pump(tester);

    // La barra de desplazamiento va al borde de la ventana, no del contenido.
    expect(tester.getSize(find.byType(Scrollable).first).width, 1200);
    expect(tester.getTopLeft(find.text('Tus álbumes')).dx, 240 + 20);
  });

  group('saludo', () {
    testWidgets('con el perfil, dice el nombre', (tester) async {
      await SignedInApp.pump(tester);

      expect(find.textContaining(RegExp(r'^Buen.*, Ana$')), findsOneWidget);
    });

    testWidgets('mientras carga, dice solo el saludo', (tester) async {
      final pending = Completer<Profile>();
      await SignedInApp.pump(
        tester,
        users: FakeUsersRepository()..onMyProfile = () => pending.future,
      );

      expect(find.textContaining(greetingAlone), findsOneWidget);
      expect(find.textContaining('Ana'), findsNothing);
    });

    testWidgets('si falla, dice solo el saludo y ningún error', (tester) async {
      await SignedInApp.pump(
        tester,
        users: FakeUsersRepository()
          ..onMyProfile = () async =>
              throw const ApiError(ApiErrorCode.network),
      );

      expect(find.textContaining(greetingAlone), findsOneWidget);
      expect(find.textContaining('No pudimos'), findsNothing);
    });
  });

  testWidgets('al cambiar de cuenta no queda el nombre anterior (RNF-02)', (
    tester,
  ) async {
    final app = await SignedInApp.pump(tester);
    expect(find.textContaining(RegExp(r', Ana$')), findsOneWidget);

    await app.container.read(sessionProvider.notifier).logOut();
    await tester.pumpAndSettle();
    final pendingLuis = Completer<Profile>();
    app.users.onMyProfile = () => pendingLuis.future;
    await app.container
        .read(sessionProvider.notifier)
        .logIn(identifier: 'luis', password: 'clave-de-prueba');
    await tester.pumpAndSettle();

    // Mientras llegan los datos de Luis, ni rastro de Ana.
    expect(app.location, AppRoutes.home);
    expect(find.textContaining(greetingAlone), findsOneWidget);
    expect(find.textContaining('Ana'), findsNothing);

    pendingLuis.complete(luis);
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r', Luis$')), findsOneWidget);
  });

  testWidgets('el botón "Álbum" abre "Nuevo álbum"', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await SignedInApp.pump(tester);

    final button = find.bySemanticsLabel('Crear álbum');
    expect(tester.getSemantics(button), isSemantics(isButton: true));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.newAlbum);
    handle.dispose();
  });

  testWidgets('la barra lleva a Perfil y de vuelta a Inicio', (tester) async {
    final app = await SignedInApp.pump(tester);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.profile);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.home);
  });
}
