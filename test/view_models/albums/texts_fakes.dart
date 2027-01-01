// Dobles de textos del álbum compartidos por los tests (sin `main`).
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/descriptions_repository.dart';

Description fakeText(
  String id, {
  String text = 'Fue la primera vez que viajamos todos juntos.',
  String? by = 'ana.rios',
  String? photoId,
  bool canChange = true,
  bool canDelete = true,
}) => Description(
  id: id,
  photoId: photoId,
  text: text,
  writtenBy: by == null
      ? null
      : AlbumOwner(firstName: 'Ana', paternalSurname: 'Ríos', username: by),
  // A mediodía: el mismo día en cualquier zona horaria de la prueba.
  createdAt: DateTime.utc(2026, 12, 27, 12),
  updatedAt: DateTime.utc(2026, 12, 27, 12),
  canChange: canChange,
  canDelete: canDelete,
);

/// Doble del repositorio: responde lo que el test indique y guarda los
/// pedidos.
class FakeDescriptionsRepository implements DescriptionsRepository {
  Future<DescriptionPage> Function(String? cursor) onList = (_) async =>
      DescriptionPage(
        items: [fakeText('t2'), fakeText('t1')],
        nextCursor: null,
      );
  Future<Description> Function(String text) onWrite = (text) async =>
      fakeText('nuevo', text: text);
  Future<Description> Function(String id, String text) onChange = (
    id,
    text,
  ) async => fakeText(id, text: text);
  Future<Description> Function(String photoId, String text) onSetOnPhoto = (
    photoId,
    text,
  ) async => fakeText('de-$photoId', text: text, photoId: photoId);
  Future<void> Function(String id) onDelete = (_) async {};
  Future<void> Function(List<String> ids) onArrange = (_) async {};

  final listCalls = <(String, String?)>[];
  final writeCalls = <(String, String)>[];
  final changeCalls = <(String, String, String)>[];
  final setOnPhotoCalls = <(String, String, String)>[];
  final deleteCalls = <(String, String)>[];
  final arrangements = <(String, List<String>)>[];

  @override
  Future<DescriptionPage> list(String albumId, {String? cursor}) {
    listCalls.add((albumId, cursor));
    return onList(cursor);
  }

  @override
  Future<Description> write(String albumId, String text) {
    writeCalls.add((albumId, text));
    return onWrite(text);
  }

  @override
  Future<Description> change(String albumId, String id, String text) {
    changeCalls.add((albumId, id, text));
    return onChange(id, text);
  }

  @override
  Future<Description> setOnPhoto(String albumId, String photoId, String text) {
    setOnPhotoCalls.add((albumId, photoId, text));
    return onSetOnPhoto(photoId, text);
  }

  @override
  Future<void> delete(String albumId, String id) {
    deleteCalls.add((albumId, id));
    return onDelete(id);
  }

  @override
  Future<void> arrange(String albumId, List<String> descriptionIds) {
    arrangements.add((albumId, descriptionIds));
    return onArrange(descriptionIds);
  }
}
