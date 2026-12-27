import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/view_models/albums/photo_download_name.dart';

import 'photos_fakes.dart';

void main() {
  const id = '0193f1a2-b3c4-7d5e-8f60-718293a4b5c6';

  test('con la fecha completa', () {
    // fakePhoto ya trae el 12 de marzo de 2026.
    final photo = fakePhoto(id);

    expect(
      photoDownloadName(photo, 'image/jpeg'),
      'memories-2026-03-12-0193f1a2.jpg',
    );
  });

  test('con mes y año, sin día', () {
    final photo = fakePhoto(id, takenOn: const PhotoDate(2026, 3));

    expect(
      photoDownloadName(photo, 'image/png'),
      'memories-2026-03-0193f1a2.png',
    );
  });

  test('solo con el año', () {
    final photo = fakePhoto(id, takenOn: const PhotoDate(1998));

    expect(
      photoDownloadName(photo, 'image/webp'),
      'memories-1998-0193f1a2.webp',
    );
  });

  test('el tipo con parámetros o en mayúsculas también sirve', () {
    final photo = fakePhoto(id);

    expect(
      photoDownloadName(photo, 'IMAGE/PNG; charset=binary'),
      endsWith('.png'),
    );
  });

  test('sin tipo, o uno que no se conoce, queda en .jpg', () {
    final photo = fakePhoto(id);

    expect(photoDownloadName(photo, null), endsWith('.jpg'));
    expect(
      photoDownloadName(photo, 'application/octet-stream'),
      endsWith('.jpg'),
    );
  });
}
