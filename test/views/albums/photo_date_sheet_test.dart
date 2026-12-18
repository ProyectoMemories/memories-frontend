import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/views/albums/photo_date_sheet.dart';

import '../widgets/birth_date_wheels.dart' show spinWheel;

void main() {
  /// La hoja dentro de un botón que la abre, para leer lo que devuelve.
  Future<List<PhotoDate?>> openSheet(
    WidgetTester tester,
    PhotoDate initial,
  ) async {
    final results = <PhotoDate?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => results.add(
                await showPhotoDateSheet(
                  context,
                  initial: initial,
                  today: DateTime(2026, 12, 15),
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

  Finder dayWheelScroll() => find.descendant(
    of: find.byKey(PhotoDateSheet.dayKey),
    matching: find.byType(ListWheelScrollView),
  );

  testWidgets('con "Sin mes" el día no se mueve y la fecha es solo el año', (
    tester,
  ) async {
    final results = await openSheet(tester, const PhotoDate(2024, 3, 12));

    await spinWheel(tester, PhotoDateSheet.monthKey, 0);

    expect(find.text('2024'), findsWidgets);
    expect(dayWheelScroll(), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(PhotoDateSheet.dayKey),
        matching: find.text('Sin día'),
      ),
      findsOneWidget,
    );
    expect(
      tester.getSemantics(find.byKey(PhotoDateSheet.dayKey)),
      matchesSemantics(
        label: 'Día',
        value: 'no disponible',
        hasEnabledState: true,
      ),
    );
    await tester.tap(find.text('Usar esta fecha'));
    await tester.pumpAndSettle();
    expect(results, [const PhotoDate(2024)]);
  });

  testWidgets('una foto con solo el año abre en "Sin mes" y "Sin día"', (
    tester,
  ) async {
    await openSheet(tester, const PhotoDate(1998));

    expect(
      find.descendant(
        of: find.byKey(PhotoDateSheet.monthKey),
        matching: find.text('Sin mes'),
      ),
      findsOneWidget,
    );
    expect(dayWheelScroll(), findsNothing);
  });

  testWidgets('elegir un mes desde "Sin mes" deja el día en "Sin día"', (
    tester,
  ) async {
    final results = await openSheet(tester, const PhotoDate(1998));

    await spinWheel(tester, PhotoDateSheet.monthKey, 5);
    expect(dayWheelScroll(), findsOneWidget);
    await tester.tap(find.text('Usar esta fecha'));
    await tester.pumpAndSettle();

    expect(results, [const PhotoDate(1998, 5)]);
  });

  testWidgets('con día, "Sin mes" y otro mes: la rueda del día vuelve en '
      '"Sin día"', (tester) async {
    final results = await openSheet(tester, const PhotoDate(2024, 3, 12));

    await spinWheel(tester, PhotoDateSheet.monthKey, 0);
    await spinWheel(tester, PhotoDateSheet.monthKey, 4);

    final days = tester.widget<ListWheelScrollView>(dayWheelScroll());
    expect((days.controller! as FixedExtentScrollController).selectedItem, 0);
    await tester.tap(find.text('Usar esta fecha'));
    await tester.pumpAndSettle();
    expect(results, [const PhotoDate(2024, 4)]);
  });
}
