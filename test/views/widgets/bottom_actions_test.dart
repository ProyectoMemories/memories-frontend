import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/widgets/bottom_actions.dart';

void main() {
  testWidgets('el pie no tiene franja de color y mide como el contenido', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: BottomActions(
              child: SizedBox(
                key: Key('boton'),
                height: 48,
                width: double.infinity,
              ),
            ),
          ),
        ),
      ),
    );

    final decorated = find.descendant(
      of: find.byType(BottomActions),
      matching: find.byType(DecoratedBox),
    );
    expect(decorated, findsNothing);
    expect(tester.getSize(find.byKey(const Key('boton'))).width, 720);
  });
}
