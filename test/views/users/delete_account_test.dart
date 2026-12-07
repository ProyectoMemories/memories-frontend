import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/theme/app_colors.dart';

import '../signed_in_app.dart';
import '../signed_out_app.dart' show textFieldLabeled;

void main() {
  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Eliminar cuenta'));
    await tester.pumpAndSettle();
  }

  Future<SignedInApp> openSheet(WidgetTester tester) async {
    final app = await SignedInApp.pump(tester);
    await openProfile(tester);
    await tester.tap(find.text('Eliminar cuenta'));
    await tester.pumpAndSettle();
    return app;
  }

  Finder sheetButton(String label) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(label));

  testWidgets('la fila va en rojo, al final, con su subtítulo', (tester) async {
    await SignedInApp.pump(tester);
    await openProfile(tester);

    final title = tester.widget<Text>(find.text('Eliminar cuenta'));
    expect(title.style?.color, AppColors.danger);
    expect(title.style?.fontSize, 15);
    expect(title.style?.fontWeight, FontWeight.w800);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.delete_outline)).color,
      AppColors.danger,
    );
    final subtitle = tester.widget<Text>(
      find.text('Tienes 30 días para arrepentirte'),
    );
    expect(subtitle.style?.color, AppColors.textSecondary);
    expect(
      tester.getTopLeft(find.text('Eliminar cuenta')).dy,
      greaterThan(tester.getTopLeft(find.text('Desactivar cuenta')).dy),
    );
  });

  testWidgets('la hoja explica qué pasa y el botón es rojo', (tester) async {
    await openSheet(tester);

    expect(find.text('¿Eliminar tu cuenta?'), findsOneWidget);
    for (final text in [
      'para arrepentirte',
      'los álbumes de los que eres dueño',
      'usuario eliminado',
    ]) {
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.textContaining(text, findRichText: true),
        ),
        findsOneWidget,
      );
    }
    expect(textFieldLabeled('Contraseña actual'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.ancestor(
        of: sheetButton('Eliminar cuenta'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.style?.backgroundColor?.resolve({}), AppColors.danger);
    expect(sheetButton('Cancelar'), findsOneWidget);
  });

  testWidgets('contraseña incorrecta: lo dice el campo y sigue la hoja', (
    tester,
  ) async {
    final app = await openSheet(tester);
    app.repository.onDeleteAccount = (_) async =>
        throw const ApiError(ApiErrorCode.currentPasswordIncorrect);

    await tester.enterText(textFieldLabeled('Contraseña actual'), 'otra');
    await tester.tap(sheetButton('Eliminar cuenta'));
    await tester.pumpAndSettle();

    expect(find.text('La contraseña actual no es correcta.'), findsOneWidget);
    expect(find.text('¿Eliminar tu cuenta?'), findsOneWidget);
  });

  testWidgets('al eliminar va a Iniciar sesión con el aviso (RN-14)', (
    tester,
  ) async {
    final app = await openSheet(tester);

    await tester.enterText(textFieldLabeled('Contraseña actual'), 'actual-1');
    await tester.tap(sheetButton('Eliminar cuenta'));
    await tester.pumpAndSettle();

    expect(app.repository.deletions, ['actual-1']);
    expect(app.location, AppRoutes.login);
    expect(
      find.text(
        'Tu cuenta se eliminará en 30 días. Para cancelarlo, inicia sesión '
        'antes.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('mientras elimina, Cancelar y atrás no cierran la hoja', (
    tester,
  ) async {
    final app = await openSheet(tester);
    final pending = Completer<void>();
    app.repository.onDeleteAccount = (_) => pending.future;

    await tester.enterText(textFieldLabeled('Contraseña actual'), 'actual-1');
    await tester.tap(sheetButton('Eliminar cuenta'));
    await tester.pump();

    await tester.tap(sheetButton('Cancelar'), warnIfMissed: false);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('¿Eliminar tu cuenta?'), findsOneWidget);

    pending.complete();
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.login);
  });
}
