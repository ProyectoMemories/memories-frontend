import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/theme/app_colors.dart';
import 'package:memories/views/theme/app_theme.dart';
import 'package:memories/views/widgets/date_wheel_sheet.dart';

import 'birth_date_wheels.dart';

final _today = DateTime(2026, 12, 2);
final _first = DateTime(_today.year - 120);

/// Nota de prueba: la hoja muestra lo que le den (la edad la arma Registro).
DateNote _note(DateTime date) =>
    (text: 'Nota ${date.year}', warning: date.year > 2012);

void main() {
  /// Abre la hoja y devuelve lo que entregue al cerrarse.
  Future<List<DateTime?>> openSheet(
    WidgetTester tester, {
    DateTime? initialDate,
    DateTime? today,
    String title = '¿Cuándo naciste?',
    DateTime? startAt,
    DateNote Function(DateTime date)? describe = _note,
  }) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final results = <DateTime?>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => results.add(
                await showDateWheelSheet(
                  context,
                  title: title,
                  initialDate: initialDate,
                  startAt: startAt ?? DateTime((today ?? _today).year - 18),
                  firstDate: _first,
                  lastDate: today ?? _today,
                  describe: describe,
                ),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return results;
  }

  bool canUse(WidgetTester tester) =>
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Usar esta fecha'),
          )
          .onPressed !=
      null;

  testWidgets('sin fecha: pide mover las ruedas y no deja confirmar', (
    tester,
  ) async {
    await openSheet(tester);

    expect(find.text('¿Cuándo naciste?'), findsOneWidget);
    expect(find.text('Mueve las ruedas para elegir tu fecha.'), findsOneWidget);
    expect(canUse(tester), isFalse);
  });

  testWidgets('al mover una rueda muestra la fecha y la edad, y la devuelve', (
    tester,
  ) async {
    final results = await openSheet(tester);

    await spinWheel(tester, DateWheelSheet.yearKey, 2000 - _first.year);
    await spinWheel(tester, DateWheelSheet.monthKey, 4);
    await spinWheel(tester, DateWheelSheet.dayKey, 16);

    expect(find.text('17 de mayo de 2000'), findsOneWidget);
    expect(find.text('Nota 2000'), findsOneWidget);
    expect(canUse(tester), isTrue);
    await tester.tap(find.text('Usar esta fecha'));
    await tester.pumpAndSettle();
    expect(results, [DateTime(2000, 5, 17)]);
  });

  testWidgets('el 31 de enero pasa a 28 de febrero al cambiar de mes', (
    tester,
  ) async {
    await openSheet(tester);

    await spinWheel(tester, DateWheelSheet.yearKey, 2001 - _first.year);
    await spinWheel(tester, DateWheelSheet.dayKey, 30);
    expect(find.text('31 de enero de 2001'), findsOneWidget);
    await spinWheel(tester, DateWheelSheet.monthKey, 1);

    expect(find.text('28 de febrero de 2001'), findsOneWidget);
  });

  testWidgets('no se puede pasar de hoy', (tester) async {
    await openSheet(tester);

    await spinWheel(tester, DateWheelSheet.yearKey, _today.year - _first.year);
    await spinWheel(tester, DateWheelSheet.monthKey, 11);
    await spinWheel(tester, DateWheelSheet.dayKey, 20);

    expect(find.text('2 de diciembre de 2026'), findsOneWidget);
  });

  testWidgets('una nota de aviso se pinta en rojo y no bloquea', (
    tester,
  ) async {
    await openSheet(tester);

    await spinWheel(tester, DateWheelSheet.yearKey, 2016 - _first.year);

    final note = tester.widget<Text>(find.text('Nota 2016'));
    expect(note.style?.color, AppColors.danger);
    expect(canUse(tester), isTrue);
  });

  testWidgets('con una fecha ya elegida arranca en ella y deja confirmar', (
    tester,
  ) async {
    await openSheet(tester, initialDate: DateTime(2000, 5, 17));

    expect(find.text('17 de mayo de 2000'), findsOneWidget);
    expect(canUse(tester), isTrue);
  });

  testWidgets('Cancelar cierra sin fecha', (tester) async {
    final results = await openSheet(tester);

    await spinWheel(tester, DateWheelSheet.yearKey, 2000 - _first.year);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(results, [null]);
  });

  testWidgets('tocar un valor de la rueda lo elige', (tester) async {
    await openSheet(tester);

    // Sin fecha arranca en 2008; el año de abajo es 2009.
    await tester.tap(find.text('2009'));
    await tester.pumpAndSettle();

    expect(find.text('1 de enero de 2009'), findsOneWidget);
  });

  testWidgets('para el lector de pantalla cada rueda es ajustable', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openSheet(tester);

    expect(
      tester.getSemantics(find.byKey(DateWheelSheet.yearKey)),
      isSemantics(
        label: 'Año',
        value: '2008',
        increasedValue: '2009',
        decreasedValue: '2007',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.byKey(DateWheelSheet.monthKey)),
      isSemantics(label: 'Mes', value: 'enero'),
    );
    handle.dispose();
  });

  group('no pasar de hoy (hoy = 17/05/2026)', () {
    final may17 = DateTime(2026, 5, 17);
    final first = DateTime(may17.year - 120);

    testWidgets('diciembre de 2000 → año 2026 queda en mayo y hasta el 17', (
      tester,
    ) async {
      await openSheet(
        tester,
        initialDate: DateTime(2000, 12, 31),
        today: may17,
      );

      await spinWheel(tester, DateWheelSheet.yearKey, 2026 - first.year);

      expect(find.text('17 de mayo de 2026'), findsOneWidget);
    });

    testWidgets('29/02/2004 → año 2005 pasa a 28/02/2005', (tester) async {
      await openSheet(tester, initialDate: DateTime(2004, 2, 29), today: may17);

      await spinWheel(tester, DateWheelSheet.yearKey, 2005 - first.year);

      expect(find.text('28 de febrero de 2005'), findsOneWidget);
    });

    testWidgets('29/02/2000 → año 2004 (bisiesto) se queda en el 29', (
      tester,
    ) async {
      await openSheet(tester, initialDate: DateTime(2000, 2, 29), today: may17);

      await spinWheel(tester, DateWheelSheet.yearKey, 2004 - first.year);

      expect(find.text('29 de febrero de 2004'), findsOneWidget);
    });
  });

  testWidgets('tocar el valor del centro también cuenta como elegido', (
    tester,
  ) async {
    await openSheet(tester);

    // Sin fecha arranca en el 1 de enero de 2008, que queda al centro.
    await tester.tap(find.text('2008'));
    await tester.pumpAndSettle();

    expect(find.text('1 de enero de 2008'), findsOneWidget);
    expect(canUse(tester), isTrue);
  });

  testWidgets('con teclado: Tab llega a la rueda y las flechas la mueven', (
    tester,
  ) async {
    await openSheet(tester, initialDate: DateTime(2000, 5, 17));

    // Tab hasta que la rueda del día tenga el foco.
    bool dayFocused() =>
        Focus.of(tester.element(find.text('17').first)).hasPrimaryFocus;
    for (var i = 0; i < 6 && !dayFocused(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(dayFocused(), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('18 de mayo de 2000'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(find.text('16 de mayo de 2000'), findsOneWidget);
  });

  testWidgets('en web también se arrastra con el mouse', (tester) async {
    await openSheet(tester, initialDate: DateTime(2000, 5, 17));

    final day = find.byKey(DateWheelSheet.dayKey);
    final gesture = await tester.startGesture(
      tester.getCenter(day),
      kind: PointerDeviceKind.mouse,
    );
    // Despacio, para que no sea un lanzamiento.
    for (var i = 0; i < 12; i++) {
      await gesture.moveBy(const Offset(0, -11));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();

    // Se movió: ya no es el 17 (con el mouse antes no se podía arrastrar).
    expect(find.text('17 de mayo de 2000'), findsNothing);
    expect(find.text('20 de mayo de 2000'), findsOneWidget);
  });

  testWidgets('sirve para otras fechas: título, inicio y sin nota', (
    tester,
  ) async {
    final results = await openSheet(
      tester,
      title: '¿Qué día fue?',
      startAt: DateTime(2026, 3, 12),
      describe: null,
    );

    expect(find.text('¿Qué día fue?'), findsOneWidget);
    await spinWheel(tester, DateWheelSheet.dayKey, 13);
    expect(find.text('14 de marzo de 2026'), findsOneWidget);
    expect(find.textContaining('Nota'), findsNothing);
    await tester.tap(find.text('Usar esta fecha'));
    await tester.pumpAndSettle();
    expect(results, [DateTime(2026, 3, 14)]);
  });
}
