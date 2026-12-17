import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/theme/app_layout.dart';
import 'package:memories/views/widgets/max_width_box.dart';

void main() {
  test('centeredSide deja el contenido en 720 y nunca da menos de 0', () {
    expect(centeredSide(1200), 240);
    expect(centeredSide(AppLayout.wideWidth), 0);
    expect(centeredSide(400), 0);
  });

  testWidgets('en PC la lista ocupa toda la ventana y el contenido 720 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const item = Key('item');

    await tester.pumpWidget(
      MaterialApp(
        home: CenteredScrollArea(
          builder: (context, side, _) => ListView(
            padding: EdgeInsets.symmetric(horizontal: side),
            children: const [SizedBox(key: item, height: 40)],
          ),
        ),
      ),
    );

    // La barra de desplazamiento va en el borde de lo que mide la lista.
    expect(tester.getSize(find.byType(Scrollable)).width, 1200);
    expect(
      tester.getRect(find.byKey(item)),
      const Rect.fromLTWH(240, 0, 720, 40),
    );
  });
}
