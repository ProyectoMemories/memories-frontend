import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/theme/app_theme.dart';
import 'package:memories/views/widgets/app_sheet.dart';

void main() {
  Future<void> open(WidgetTester tester, {required bool canDragToClose}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppSheet<void>(
                context,
                canDragToClose: canDragToClose,
                builder: (_) => const Text('Título'),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  for (final canDragToClose in [true, false]) {
    testWidgets(
      'con canDragToClose $canDragToClose: barrita de 42 × 5 y 14 px hasta '
      'el contenido',
      (tester) async {
        await open(tester, canDragToClose: canDragToClose);

        final handle = tester.getRect(find.byType(SheetHandle).first);
        final bar = tester.getSize(
          find.descendant(
            of: find.byType(SheetHandle),
            matching: find.byType(Container),
          ),
        );
        expect(bar, const Size(42, 5));
        expect(tester.getTopLeft(find.text('Título')).dy - handle.bottom, 14);
        // Siempre 12 px desde el borde de la hoja hasta la barrita.
        final sheetTop = tester.getTopLeft(find.byType(BottomSheet)).dy;
        expect(handle.top - sheetTop, 12);
      },
    );
  }
}
