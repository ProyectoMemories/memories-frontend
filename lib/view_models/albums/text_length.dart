import 'package:flutter/services.dart';

/// Hasta cuántos caracteres tiene un texto del álbum (RN-36, D39).
const maxTextLength = 2000;

/// El largo como lo cuenta la base, `char_length(btrim(text))` (P7): sin
/// los espacios de los bordes y por punto de código, así un emoji compuesto
/// (👨‍👩‍👧) son varios. El `maxLength` de Flutter cuenta grafemas y dejaría
/// pasar textos que la API rechaza.
int textLength(String text) => text.trim().runes.length;

/// Si el texto se puede guardar: de 1 a [maxTextLength] sin los bordes.
bool isValidText(String text) {
  final length = textLength(text);
  return length >= 1 && length <= maxTextLength;
}

/// No deja escribir más de [maxLength] contado con [textLength]: lo que se
/// pega de más se ignora y queda lo que había.
class TextLengthFormatter extends TextInputFormatter {
  const TextLengthFormatter([this.maxLength = maxTextLength]);

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => textLength(newValue.text) <= maxLength ? newValue : oldValue;
}
