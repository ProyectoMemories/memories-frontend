// Dobles de albums compartidos por los tests (sin `main`, para no importar
// un archivo de tests desde otro).
import 'package:memories/repositories/albums_repository.dart';

Album fakeAlbum(
  String name, {
  String? id,
  AlbumRole role = AlbumRole.owner,
  AlbumCategory category = const AlbumCategory.base(AlbumBaseCategory.travel),
  String? description,
  AlbumDates? dates,
}) => Album(
  id: id ?? 'id-$name',
  name: name,
  category: category,
  description: description,
  dates: dates,
  role: role,
);

/// Doble del repositorio: responde lo que el test indique y guarda los
/// pedidos.
class FakeAlbumsRepository implements AlbumsRepository {
  Future<AlbumPage> Function(String? cursor) onList = (_) async => AlbumPage(
    items: [fakeAlbum('Familia'), fakeAlbum('Viaje')],
    nextCursor: null,
  );
  Future<Album> Function(String id) onAlbum = (id) async =>
      fakeAlbum('Viaje', id: id);
  Future<Album> Function(AlbumDraft draft) onCreate = (draft) async =>
      fakeAlbum(draft.name, id: 'nuevo', category: draft.category);
  Future<Album> Function(String id, AlbumChanges changes) onUpdate = (
    id,
    changes,
  ) async => fakeAlbum(changes.name ?? 'Viaje', id: id);
  Future<void> Function(String id) onDelete = (_) async {};

  final List<String?> listCalls = [];
  final List<String> albumCalls = [];
  final List<AlbumDraft> creates = [];
  final List<(String, AlbumChanges)> updates = [];
  final List<String> deletes = [];

  @override
  Future<AlbumPage> myAlbums({String? cursor}) {
    listCalls.add(cursor);
    return onList(cursor);
  }

  @override
  Future<Album> album(String id) {
    albumCalls.add(id);
    return onAlbum(id);
  }

  @override
  Future<Album> create(AlbumDraft draft) {
    creates.add(draft);
    return onCreate(draft);
  }

  @override
  Future<Album> update(String id, AlbumChanges changes) {
    updates.add((id, changes));
    return onUpdate(id, changes);
  }

  @override
  Future<void> delete(String id) {
    deletes.add(id);
    return onDelete(id);
  }
}
