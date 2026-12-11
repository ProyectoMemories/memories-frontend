import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/view_models/albums/tag_name.dart';

void main() {
  test('normalizeTag quita espacios, el # inicial y pasa a minúsculas', () {
    expect(normalizeTag('  #Cusco '), 'cusco');
    expect(normalizeTag('Promo2026'), 'promo2026');
    expect(normalizeTag('##doble'), '#doble');
  });

  test('isValidTag acepta letras con tilde, ñ, dígitos y _', () {
    for (final name in ['cusco', 'año', 'josé_maría', 'promo2026', '_']) {
      expect(isValidTag(name), isTrue, reason: name);
    }
    expect(isValidTag('a' * 50), isTrue);
  });

  test('isValidTag rechaza vacío, espacios, guion, # y más de 50', () {
    for (final name in ['', 'machu picchu', 'fin-de-año', '#doble', 'a.b']) {
      expect(isValidTag(name), isFalse, reason: name);
    }
    expect(isValidTag('a' * 51), isFalse);
  });

  test('isTagLimitReached: con 9 queda lugar, con 10 no (RN-75)', () {
    List<AlbumTag> tags(int count) => [
      for (var i = 0; i < count; i++) AlbumTag('t$i', removable: true),
    ];
    expect(isTagLimitReached(tags(9)), isFalse);
    expect(isTagLimitReached(tags(10)), isTrue);
  });
}
