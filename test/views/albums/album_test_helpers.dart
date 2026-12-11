// Ayudas de los widget tests de albums (sin `main`).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/widgets/app_date_field.dart';
import 'package:memories/views/widgets/app_text_field.dart';
import 'package:memories/views/widgets/date_wheel_sheet.dart';

import '../widgets/birth_date_wheels.dart' show spinWheel;

/// Abre el campo de fecha con etiqueta [label], elige [date] con las ruedas
/// y la confirma.
Future<void> pickAlbumDate(
  WidgetTester tester,
  String label,
  DateTime date,
) async {
  final finder = find.byWidgetPredicate(
    (widget) => widget is AppDateField && widget.label == label,
  );
  final field = tester.widget<AppDateField>(finder);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await spinWheel(
    tester,
    DateWheelSheet.yearKey,
    date.year - field.firstDate.year,
  );
  await spinWheel(tester, DateWheelSheet.monthKey, date.month - 1);
  await spinWheel(tester, DateWheelSheet.dayKey, date.day - 1);
  await tester.ensureVisible(find.text('Usar esta fecha'));
  await tester.tap(find.text('Usar esta fecha'));
  await tester.pumpAndSettle();
}

/// El campo de texto cuya etiqueta es [label].
Finder fieldLabeled(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is AppTextField && widget.label == label,
  ),
  matching: find.byType(TextField),
);

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
