import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/views/legal/policy_markdown.dart';
import 'package:memories/views/theme/app_theme.dart';

void main() {
  group('parsePolicyMarkdown', () {
    test('títulos, secciones, viñetas y párrafos', () {
      final blocks = parsePolicyMarkdown(
        '# Política\n'
        '\n'
        'Primera línea\n'
        'sigue el párrafo.\n'
        '\n'
        '## 1. Datos\n'
        '- uno\n'
        '- dos\n'
        'Otro párrafo.\n',
      );

      expect(blocks, const [
        PolicyBlock(PolicyBlockKind.title, 'Política'),
        PolicyBlock(
          PolicyBlockKind.paragraph,
          'Primera línea sigue el párrafo.',
        ),
        PolicyBlock(PolicyBlockKind.section, '1. Datos'),
        PolicyBlock(PolicyBlockKind.bullet, 'uno'),
        PolicyBlock(PolicyBlockKind.bullet, 'dos'),
        PolicyBlock(PolicyBlockKind.paragraph, 'Otro párrafo.'),
      ]);
    });

    test('texto sin Markdown es un párrafo tal cual', () {
      expect(parsePolicyMarkdown('Hola, ### esto no es título'), const [
        PolicyBlock(PolicyBlockKind.paragraph, 'Hola, ### esto no es título'),
      ]);
      expect(parsePolicyMarkdown(''), isEmpty);
    });

    test('acepta finales de línea de Windows', () {
      expect(parsePolicyMarkdown('# A\r\n\r\nB\r\n'), const [
        PolicyBlock(PolicyBlockKind.title, 'A'),
        PolicyBlock(PolicyBlockKind.paragraph, 'B'),
      ]);
    });
  });

  group('parseBold', () {
    test('separa las negritas', () {
      expect(parseBold('**Tu cuenta:** nombre y **correo**.'), [
        ('Tu cuenta:', true),
        (' nombre y ', false),
        ('correo', true),
        ('.', false),
      ]);
    });

    test('un ** sin cerrar queda como texto', () {
      expect(parseBold('2 ** 3'), [('2 ** 3', false)]);
    });
  });

  testWidgets('los títulos se leen como títulos y la negrita se ve', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: PolicyMarkdown(
            '# Política\n\n## 1. Datos\n\n- **Tu cuenta:** nombre.',
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('Política')),
      isSemantics(isHeader: true),
    );
    expect(
      tester.getSemantics(find.text('1. Datos')),
      isSemantics(isHeader: true),
    );
    final bullet = tester.widget<RichText>(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText() == 'Tu cuenta: nombre.',
      ),
    );
    final spans = <TextSpan>[];
    bullet.text.visitChildren((span) {
      if (span is TextSpan && span.text != null) spans.add(span);
      return true;
    });
    final bold = spans.firstWhere((span) => span.text == 'Tu cuenta:');
    expect(bold.style?.fontWeight, FontWeight.w800);
    final plain = spans.firstWhere((span) => span.text == ' nombre.');
    expect(plain.style?.fontWeight, isNot(FontWeight.w800));
    handle.dispose();
  });
}
