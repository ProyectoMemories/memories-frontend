import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/view_models/albums/photo_rules.dart';

Album _album(AlbumRole role) => Album(
  id: 'a1',
  name: 'Viaje',
  category: const AlbumCategory.base(AlbumBaseCategory.travel),
  description: null,
  dates: null,
  role: role,
);

Photo _photo({String? by}) => Photo(
  id: 'f1',
  takenOn: const PhotoDate(2026, 3),
  width: 10,
  height: 10,
  uploadedBy: by == null
      ? null
      : AlbumOwner(firstName: 'Ana', paternalSurname: 'Ríos', username: by),
  createdAt: DateTime.utc(2026),
);

void main() {
  test('el dueño borra cualquiera, incluso de una cuenta eliminada', () {
    final owner = _album(AlbumRole.owner);

    expect(canDeletePhoto(owner, _photo(by: 'otra'), 'yo'), isTrue);
    expect(canDeletePhoto(owner, _photo(), 'yo'), isTrue);
  });

  test('el editor borra solo las suyas (RN-54)', () {
    final editor = _album(AlbumRole.editor);

    expect(canDeletePhoto(editor, _photo(by: 'yo'), 'yo'), isTrue);
    expect(canDeletePhoto(editor, _photo(by: 'otra'), 'yo'), isFalse);
    expect(canDeletePhoto(editor, _photo(), 'yo'), isFalse);
  });

  test('el lector no borra, ni siquiera algo que subió antes', () {
    expect(
      canDeletePhoto(_album(AlbumRole.viewer), _photo(by: 'yo'), 'yo'),
      isFalse,
    );
  });

  test('sin perfil cargado, el editor no ve el botón', () {
    expect(
      canDeletePhoto(_album(AlbumRole.editor), _photo(by: 'yo'), null),
      isFalse,
    );
  });
}
