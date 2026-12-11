import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/widgets/app_date_field.dart';
import 'package:memories/views/widgets/date_wheel_sheet.dart';

/// Lleva la rueda [wheel] de la hoja de la fecha al valor número [index].
Future<void> spinWheel(WidgetTester tester, Key wheel, int index) async {
  final list = tester.widget<ListWheelScrollView>(
    find.descendant(
      of: find.byKey(wheel),
      matching: find.byType(ListWheelScrollView),
    ),
  );
  (list.controller! as FixedExtentScrollController).jumpToItem(index);
  await tester.pumpAndSettle();
}

/// Abre la hoja desde el campo, elige [date] ("dd/mm/aaaa") con las ruedas y
/// la confirma.
Future<void> pickBirthDate(WidgetTester tester, String date) async {
  final [day, month, year] = date.split('/').map(int.parse).toList();
  final field = tester.widget<AppDateField>(find.byType(AppDateField));
  await tester.ensureVisible(find.byType(AppDateField));
  await tester.tap(find.byType(AppDateField));
  await tester.pumpAndSettle();
  // Primero el año y el mes: el día depende de ellos.
  await spinWheel(tester, DateWheelSheet.yearKey, year - field.firstDate.year);
  await spinWheel(tester, DateWheelSheet.monthKey, month - 1);
  await spinWheel(tester, DateWheelSheet.dayKey, day - 1);
  await tester.ensureVisible(find.text('Usar esta fecha'));
  await tester.tap(find.text('Usar esta fecha'));
  await tester.pumpAndSettle();
}
