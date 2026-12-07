import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/views/app_router.dart';

import '../signed_in_app.dart';
import '../signed_out_app.dart' show textFieldLabeled;

void main() {
  Future<SignedInApp> openSheet(WidgetTester tester) async {
    final app = await SignedInApp.pump(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desactivar cuenta'));
    await tester.pumpAndSettle();
    return app;
  }

  Finder sheetButton(String label) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(label));

  testWidgets('la fila está en la segunda tarjeta, bajo Cerrar sesión', (
    tester,
  ) async {
    await SignedInApp.pump(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Vuelve cuando quieras'), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Desactivar cuenta')).dy,
      greaterThan(tester.getTopLeft(find.text('Cerrar sesión')).dy),
    );
  });

  testWidgets('las filas tienen el mismo estilo de título', (tester) async {
    await SignedInApp.pump(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    final styles = [
      'Editar perfil',
      'Cambiar contraseña',
      'Cerrar sesión',
      'Desactivar cuenta',
    ].map((label) => tester.widget<Text>(find.text(label)).style).toList();
    for (final style in styles) {
      expect(style?.fontSize, 15);
      expect(style?.fontWeight, FontWeight.w800);
    }
  });

  testWidgets('la hoja explica qué pasa y pide la contraseña', (tester) async {
    await openSheet(tester);

    expect(find.text('¿Desactivar tu cuenta?'), findsOneWidget);
    expect(
      find.textContaining('No podrás usar la app', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('siguen visibles', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('solo inicia sesión', findRichText: true),
      findsOneWidget,
    );
    expect(textFieldLabeled('Contraseña actual'), findsOneWidget);
    expect(sheetButton('Desactivar cuenta'), findsOneWidget);
    expect(sheetButton('Cancelar'), findsOneWidget);
  });

  testWidgets('Cancelar cierra la hoja sin desactivar', (tester) async {
    final app = await openSheet(tester);

    await tester.tap(sheetButton('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('¿Desactivar tu cuenta?'), findsNothing);
    expect(app.repository.deactivations, isEmpty);
    expect(app.location, AppRoutes.profile);
  });

  testWidgets('contraseña incorrecta: lo dice el campo y sigue la hoja', (
    tester,
  ) async {
    final app = await openSheet(tester);
    app.repository.onDeactivateAccount = (_) async =>
        throw const ApiError(ApiErrorCode.currentPasswordIncorrect);

    await tester.enterText(textFieldLabeled('Contraseña actual'), 'otra');
    await tester.tap(sheetButton('Desactivar cuenta'));
    await tester.pumpAndSettle();

    expect(find.text('La contraseña actual no es correcta.'), findsOneWidget);
    expect(find.text('¿Desactivar tu cuenta?'), findsOneWidget);
  });

  testWidgets('al desactivar va a Iniciar sesión con el aviso', (tester) async {
    final app = await openSheet(tester);

    await tester.enterText(textFieldLabeled('Contraseña actual'), 'actual-1');
    await tester.tap(sheetButton('Desactivar cuenta'));
    await tester.pumpAndSettle();

    expect(app.repository.deactivations, ['actual-1']);
    expect(app.location, AppRoutes.login);
    expect(
      find.text('Tu cuenta está desactivada. Para volver, inicia sesión.'),
      findsOneWidget,
    );
  });

  testWidgets('mientras desactiva, Cancelar y atrás no hacen nada', (
    tester,
  ) async {
    final app = await openSheet(tester);
    final pending = Completer<void>();
    app.repository.onDeactivateAccount = (_) => pending.future;

    await tester.enterText(textFieldLabeled('Contraseña actual'), 'actual-1');
    await tester.tap(sheetButton('Desactivar cuenta'));
    await tester.pump();

    await tester.tap(sheetButton('Cancelar'), warnIfMissed: false);
    await tester.binding.handlePopRoute();
    // Tocar fuera de la hoja tampoco la cierra.
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(find.text('¿Desactivar tu cuenta?'), findsOneWidget);

    pending.complete();
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.login);
  });
}
