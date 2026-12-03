import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/auth/register_view.dart' show ageNote;
import 'package:memories/views/theme/app_theme.dart';
import 'package:memories/views/widgets/birth_date_sheet.dart';

import 'birth_date_wheels.dart';

final _today = DateTime(2026, 12, 2);
final _first = DateTime(_today.year - 120);

void main() {
  /// Abre la hoja y devuelve lo que entregue al cerrarse.
  Future<List<DateTime?>> openSheet(
    WidgetTester tester, {
    DateTime? initialDate,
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
                await showBirthDateSheet(
                  context,
                  initialDate: initialDate,
                  firstDate: _first,
                  lastDate: _today,
                  describe: (date) => ageNote(date, _today),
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

    await spinWheel(tester, BirthDateSheet.yearKey, 2000 - _first.year);
    await spinWheel(tester, BirthDateSheet.monthKey, 4);
    await spinWheel(tester, BirthDateSheet.dayKey, 16);

    expect(find.text('17 de mayo de 2000'), findsOneWidget);
    expect(find.text('Tienes 26 años.'), findsOneWidget);
    expect(canUse(tester), isTrue);
    await tester.tap(find.text('Usar esta fecha'));
    await tester.pumpAndSettle();
    expect(results, [DateTime(2000, 5, 17)]);
  });

  testWidgets('el 31 de enero pasa a 28 de febrero al cambiar de mes', (
    tester,
  ) async {
    await openSheet(tester);

    await spinWheel(tester, BirthDateSheet.yearKey, 2001 - _first.year);
    await spinWheel(tester, BirthDateSheet.dayKey, 30);
    expect(find.text('31 de enero de 2001'), findsOneWidget);
    await spinWheel(tester, BirthDateSheet.monthKey, 1);

    expect(find.text('28 de febrero de 2001'), findsOneWidget);
  });

  testWidgets('no se puede pasar de hoy', (tester) async {
    await openSheet(tester);

    await spinWheel(tester, BirthDateSheet.yearKey, _today.year - _first.year);
    await spinWheel(tester, BirthDateSheet.monthKey, 11);
    await spinWheel(tester, BirthDateSheet.dayKey, 20);

    expect(find.text('2 de diciembre de 2026'), findsOneWidget);
  });

  testWidgets('con menos de 14 años lo avisa sin bloquear', (tester) async {
    await openSheet(tester);

    await spinWheel(tester, BirthDateSheet.yearKey, 2016 - _first.year);

    expect(
      find.text(
        'Con esta fecha tendrías 10 años. Memories es para personas de 14 '
        'años o más.',
      ),
      findsOneWidget,
    );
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

    await spinWheel(tester, BirthDateSheet.yearKey, 2000 - _first.year);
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
      tester.getSemantics(find.byKey(BirthDateSheet.yearKey)),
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
      tester.getSemantics(find.byKey(BirthDateSheet.monthKey)),
      isSemantics(label: 'Mes', value: 'enero'),
    );
    handle.dispose();
  });

  test('ageNote: edad con 14 o más; aviso con menos', () {
    expect(ageNote(DateTime(2000, 5, 17), _today), (
      text: 'Tienes 26 años.',
      warning: false,
    ));
    expect(ageNote(DateTime(2025, 1, 1), _today).text, contains('1 año.'));
    expect(ageNote(DateTime(2016, 1, 1), _today).warning, isTrue);
  });
}
