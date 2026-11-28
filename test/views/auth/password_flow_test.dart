import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/app_router.dart';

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
}
