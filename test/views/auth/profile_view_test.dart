import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/users/users_fakes.dart' show luis;
import '../signed_in_app.dart';
import '../signed_out_app.dart' show textFieldLabeled;

void main() {
  testWidgets('Perfil muestra quién soy y Cerrar sesión', (tester) async {
    final app = await SignedInApp.pump(tester);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.profile);
    expect(find.text('Ana Paz'), findsOneWidget);
    expect(find.text('@ana.paz · ana@ejemplo.pe'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
    // Inicio ya pidió el perfil: Perfil no lo vuelve a pedir.
    expect(app.users.calls, 1);
  });

  testWidgets('al entrar con otra cuenta se ven sus datos (RNF-02)', (
    tester,
  ) async {
    final app = await SignedInApp.pump(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Paz'), findsOneWidget);

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    app.users.onMyProfile = () async => luis;
    await app.container
        .read(sessionProvider.notifier)
        .logIn(identifier: 'luis', password: 'clave-de-prueba');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Luis Ríos'), findsOneWidget);
    expect(find.text('Ana Paz'), findsNothing);
  });

  testWidgets('Cerrar sesión revoca la sesión y vuelve al login', (
    tester,
  ) async {
    final app = await SignedInApp.pump(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(app.logouts, 1);
    expect(app.location, AppRoutes.login);
    expect(find.text('Entrar'), findsOneWidget);
  });

  group('Cambiar contraseña', () {
    Future<SignedInApp> openChangePassword(WidgetTester tester) async {
      final app = await SignedInApp.pump(tester);
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cambiar contraseña'));
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('la fila de Perfil abre la pantalla', (tester) async {
      final app = await openChangePassword(tester);

      expect(app.location, AppRoutes.changePassword);
      expect(find.text('Cambia tu contraseña'), findsOneWidget);
      expect(textFieldLabeled('Contraseña actual'), findsOneWidget);
    });

    testWidgets('al cambiarla vuelve al login con el aviso', (tester) async {
      final app = await openChangePassword(tester);
      final changes = <(String, String)>[];
      app.repository.onChangePassword = (current, password) async =>
          changes.add((current, password));

      await tester.enterText(textFieldLabeled('Contraseña actual'), 'actual-1');
      await tester.enterText(
        textFieldLabeled('Contraseña nueva'),
        'nueva-clave-1',
      );
      await tester.enterText(
        textFieldLabeled('Confirma la contraseña nueva'),
        'nueva-clave-1',
      );
      await tester.ensureVisible(find.text('Guardar contraseña'));
      await tester.tap(find.text('Guardar contraseña'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(changes, [('actual-1', 'nueva-clave-1')]);
      expect(app.location, AppRoutes.login);
      expect(find.text('Contraseña cambiada. Inicia sesión.'), findsOneWidget);
    });

    testWidgets('con la actual incorrecta lo dice en su campo', (tester) async {
      final app = await openChangePassword(tester);
      app.repository.onChangePassword = (_, _) async =>
          throw const ApiError(ApiErrorCode.currentPasswordIncorrect);

      await tester.enterText(textFieldLabeled('Contraseña actual'), 'otra');
      await tester.enterText(
        textFieldLabeled('Contraseña nueva'),
        'nueva-clave-1',
      );
      await tester.enterText(
        textFieldLabeled('Confirma la contraseña nueva'),
        'nueva-clave-1',
      );
      await tester.ensureVisible(find.text('Guardar contraseña'));
      await tester.tap(find.text('Guardar contraseña'));
      await tester.pumpAndSettle();

      expect(find.text('La contraseña actual no es correcta.'), findsOneWidget);
      expect(app.location, AppRoutes.changePassword);
    });

    testWidgets('el botón atrás de Android vuelve a Perfil', (tester) async {
      final app = await openChangePassword(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.profile);
    });
  });
}
