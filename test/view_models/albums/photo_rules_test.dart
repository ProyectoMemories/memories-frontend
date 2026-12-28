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
  test(
    'el dueño cambia o borra cualquiera, incluso de una cuenta eliminada',
    () {
      final owner = _album(AlbumRole.owner);

      expect(canChangePhoto(owner, _photo(by: 'otra'), 'yo'), isTrue);
      expect(canChangePhoto(owner, _photo(), 'yo'), isTrue);
    },
  );

  test('el editor cambia o borra solo las suyas (RN-54, RN-83)', () {
    final editor = _album(AlbumRole.editor);

    expect(canChangePhoto(editor, _photo(by: 'yo'), 'yo'), isTrue);
    expect(canChangePhoto(editor, _photo(by: 'otra'), 'yo'), isFalse);
    expect(canChangePhoto(editor, _photo(), 'yo'), isFalse);
  });

  test('el lector no cambia ni borra, ni siquiera algo que subió antes', () {
    expect(
      canChangePhoto(_album(AlbumRole.viewer), _photo(by: 'yo'), 'yo'),
      isFalse,
    );
  });

  test('sin perfil cargado, el editor no ve el botón', () {
    expect(
      canChangePhoto(_album(AlbumRole.editor), _photo(by: 'yo'), null),
      isFalse,
    );
  });

  test('dueño y editor ordenan igual; el lector no (RN-89, D104)', () {
    expect(_album(AlbumRole.owner).canArrange, isTrue);
    expect(_album(AlbumRole.editor).canArrange, isTrue);
    expect(_album(AlbumRole.viewer).canArrange, isFalse);
  });

  test('el texto de una foto: quien la subió o el dueño (RN-91)', () {
    final owner = _album(AlbumRole.owner);
    final editor = _album(AlbumRole.editor);
    final viewer = _album(AlbumRole.viewer);

    expect(canWritePhotoText(owner, _photo(by: 'otra'), 'yo'), isTrue);
    expect(canWritePhotoText(editor, _photo(by: 'yo'), 'yo'), isTrue);
    expect(canWritePhotoText(editor, _photo(by: 'otra'), 'yo'), isFalse);
    expect(canWritePhotoText(viewer, _photo(by: 'yo'), 'yo'), isFalse);
  });
}
