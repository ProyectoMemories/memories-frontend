import 'package:flutter/services.dart';

/// Hasta cuántos caracteres tiene un texto del álbum (RN-36, D39).
const maxTextLength = 2000;

/// El largo como lo cuenta la API, `len(text.strip())` (P7): sin los
/// espacios de los bordes y por punto de código, así un emoji compuesto
/// (👨‍👩‍👧) son varios. El `maxLength` de Flutter cuenta grafemas y dejaría
/// pasar textos que la API rechaza.
int textLength(String text) => text.trim().runes.length;

/// Si el texto se puede guardar: de 1 a [maxTextLength] sin los bordes.
bool isValidText(String text) {
  final length = textLength(text);
  return length >= 1 && length <= maxTextLength;
}

/// No deja escribir más de [maxLength] contado con [textLength]. Si lo
/// pegado no cabe, entra solo lo que cabe (como el
/// `LengthLimitingTextInputFormatter` de Flutter) y el contador lo muestra.
class TextLengthFormatter extends TextInputFormatter {
  const TextLengthFormatter([this.maxLength = maxTextLength]);

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (textLength(newValue.text) <= maxLength) return newValue;
    final old = oldValue.selection.isValid
        ? oldValue.selection
        : TextSelection.collapsed(offset: oldValue.text.length);
    final before = oldValue.text.substring(0, old.start);
    final after = oldValue.text.substring(old.end);
    final inserted = _insertedText(newValue.text, before, after);
    if (inserted == null) return oldValue;
    final fitting = _fitting(before, inserted, after);
    final text = '$before$fitting$after';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: before.length + fitting.length,
      ),
    );
  }

  /// Lo que se escribió o pegó entre [before] y [after]; null si el cambio
  /// no tiene esa forma (entonces se deja lo que había).
  static String? _insertedText(String text, String before, String after) {
    if (!text.startsWith(before) || !text.endsWith(after)) return null;
    if (text.length < before.length + after.length) return null;
    return text.substring(before.length, text.length - after.length);
  }

  /// Las primeras runas de [inserted] que caben sin pasar de [maxLength].
  String _fitting(String before, String inserted, String after) {
    final runes = inserted.runes.toList();
    var low = 0;
    var high = runes.length;
    // Búsqueda binaria: los bordes con espacios hacen que el largo no
    // crezca de a uno.
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      final candidate = String.fromCharCodes(runes.take(mid));
      if (textLength('$before$candidate$after') <= maxLength) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return String.fromCharCodes(runes.take(low));
  }
}
