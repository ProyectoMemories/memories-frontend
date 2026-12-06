import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/views/app_router.dart';

import '../signed_in_app.dart';
import '../signed_out_app.dart';

void main() {
  group('Recupera tu contraseña', () {
    testWidgets('"¿Olvidaste tu contraseña?" lleva a la pantalla', (
      tester,
    ) async {
      final app = await SignedOutApp.pump(tester);

      await tester.tap(find.text('¿Olvidaste tu contraseña?'));
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.forgotPassword);
      expect(find.text('Recupera tu contraseña'), findsOneWidget);
      expect(find.text('CORREO'), findsOneWidget);
    });

    testWidgets('Enviar enlace avisa "Te enviamos el enlace"', (tester) async {
      final app = await SignedOutApp.pump(tester);
      final sent = <String>[];
      app.repository.onForgotPassword = (email) async => sent.add(email);
      app.router.go(AppRoutes.forgotPassword);
      await tester.pumpAndSettle();

      await tester.enterText(textFieldLabeled('Correo'), 'ana@ejemplo.pe');
      await tester.tap(find.text('Enviar enlace'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(sent, ['ana@ejemplo.pe']);
      expect(find.text('Te enviamos el enlace'), findsOneWidget);
    });

    testWidgets('sin correo lo marca y no envía', (tester) async {
      final app = await SignedOutApp.pump(tester);
      final sent = <String>[];
      app.repository.onForgotPassword = (email) async => sent.add(email);
      app.router.go(AppRoutes.forgotPassword);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Enviar enlace'));
      await tester.pumpAndSettle();

      expect(find.text('Escribe tu correo.'), findsOneWidget);
      expect(sent, isEmpty);
    });

    testWidgets('la flecha y el botón atrás de Android vuelven al login', (
      tester,
    ) async {
      final app = await SignedOutApp.pump(tester);
      app.router.go(AppRoutes.forgotPassword);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.login);

      app.router.go(AppRoutes.forgotPassword);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.login);
    });
  });

  group('Nueva contraseña', () {
    testWidgets('guarda y vuelve al login con el aviso', (tester) async {
      final app = await SignedOutApp.pump(tester);
      final resets = <(String, String)>[];
      app.repository.onResetPassword = (token, password) async =>
          resets.add((token, password));
      app.router.go('/reset-password?token=tok');
      await tester.pumpAndSettle();

      expect(find.text('Crea una contraseña nueva'), findsOneWidget);
      await tester.enterText(
        textFieldLabeled('Contraseña nueva'),
        'nueva-clave-1',
      );
      await tester.enterText(
        textFieldLabeled('Confirma la contraseña nueva'),
        'nueva-clave-1',
      );
      await tester.tap(find.text('Guardar contraseña'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(resets, [('tok', 'nueva-clave-1')]);
      expect(app.location, AppRoutes.login);
      expect(find.text('Contraseña cambiada. Inicia sesión.'), findsOneWidget);
    });

    testWidgets('si no coinciden, lo dice en Confirma la contraseña nueva', (
      tester,
    ) async {
      final app = await SignedOutApp.pump(tester);
      app.router.go('/reset-password?token=tok');
      await tester.pumpAndSettle();

      await tester.enterText(
        textFieldLabeled('Contraseña nueva'),
        'nueva-clave-1',
      );
      await tester.enterText(
        textFieldLabeled('Confirma la contraseña nueva'),
        'otra-clave-1',
      );
      await tester.tap(find.text('Guardar contraseña'));
      await tester.pumpAndSettle();

      expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
      expect(app.location, AppRoutes.resetPassword);
    });

    testWidgets('enlace vencido: ofrece pedir otro', (tester) async {
      final app = await SignedOutApp.pump(tester);
      app.repository.onResetPassword = (_, _) async =>
          throw const ApiError(ApiErrorCode.expiredToken);
      app.router.go('/reset-password?token=tok');
      await tester.pumpAndSettle();

      await tester.enterText(
        textFieldLabeled('Contraseña nueva'),
        'nueva-clave-1',
      );
      await tester.enterText(
        textFieldLabeled('Confirma la contraseña nueva'),
        'nueva-clave-1',
      );
      await tester.tap(find.text('Guardar contraseña'));
      await tester.pumpAndSettle();

      expect(
        find.text('El enlace venció o ya se usó. Pide uno nuevo.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Pedir otro enlace'));
      await tester.pumpAndSettle();
      expect(app.location, AppRoutes.forgotPassword);
    });

    testWidgets('con sesión abierta: la cierra y muestra el formulario', (
      tester,
    ) async {
      final app = await SignedInApp.pump(tester);
      final logout = Completer<void>();
      var logouts = 0;
      app.repository.onLogout = () {
        logouts++;
        return logout.future;
      };

      app.container.read(routerProvider).go('/reset-password?token=tok');
      await tester.pump();
      await tester.pump();
      expect(app.location, AppRoutes.resetPassword);

      // Mientras se cierra la sesión, ni la flecha ni el atrás del sistema
      // vuelven: el login, con sesión, llevaría a Inicio.
      await tester.tap(find.byTooltip('Volver'));
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(app.location, AppRoutes.resetPassword);

      logout.complete();
      await tester.pumpAndSettle();

      expect(logouts, 1);
      expect(app.location, AppRoutes.resetPassword);
      expect(find.text('Crea una contraseña nueva'), findsOneWidget);
    });
  });

  testWidgets('Cambiar contraseña: mientras guarda no se puede volver', (
    tester,
  ) async {
    final app = await SignedInApp.pump(tester);
    final saving = Completer<void>();
    app.repository.onChangePassword = (_, _) => saving.future;
    app.container.read(routerProvider).go(AppRoutes.changePassword);
    await tester.pumpAndSettle();

    await tester.enterText(textFieldLabeled('Contraseña actual'), 'actual-1');
    await tester.enterText(textFieldLabeled('Contraseña nueva'), 'nueva-1234');
    await tester.enterText(
      textFieldLabeled('Confirma la contraseña nueva'),
      'nueva-1234',
    );
    await tester.tap(find.text('Guardar contraseña'));
    await tester.pump();

    await tester.tap(find.byTooltip('Volver'));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(app.location, AppRoutes.changePassword);

    saving.complete();
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.login);
  });
}
