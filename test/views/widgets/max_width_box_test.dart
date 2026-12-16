import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/theme/app_layout.dart';
import 'package:memories/views/widgets/max_width_box.dart';

void main() {
  Future<double> widthIn(WidgetTester tester, double screen) async {
    tester.view.physicalSize = Size(screen, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const key = Key('contenido');
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MaxWidthBox(
          child: SizedBox(key: key, width: double.infinity),
        ),
      ),
    );
    return tester.getSize(find.byKey(key)).width;
  }

  testWidgets('en la web todas las pantallas usan el mismo ancho', (
    tester,
  ) async {
    expect(await widthIn(tester, 1920), AppLayout.wideWidth);
  });

  testWidgets('en el teléfono ocupa toda la pantalla', (tester) async {
    expect(await widthIn(tester, 390), 390);
  });
}
