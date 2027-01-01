// Dobles de recuerdos compartidos por los tests (sin `main`).
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/memories_repository.dart';

import '../albums/photos_fakes.dart' show FakeImage;

Memory fakeMemory(
  String id, {
  String title = 'Amanecer en Machu Picchu',
  MemoryType type = MemoryType.book,
  MemoryStatus status = MemoryStatus.ready,
  String? by = 'ana.rios',
  int pageCount = 4,
  int photoCount = 3,
  bool canDelete = true,
}) => Memory(
  id: id,
  title: title,
  type: type,
  status: status,
  // A mediodía: el mismo día en cualquier zona horaria de la prueba.
  generatedAt: DateTime.utc(2026, 10, 22, 12),
  createdBy: by == null
      ? null
      : AlbumOwner(firstName: 'Ana', paternalSurname: 'Ríos', username: by),
  pageCount: status == MemoryStatus.ready ? pageCount : 0,
  photoCount: photoCount,
  textCount: type == MemoryType.book ? 1 : 0,
  canDelete: canDelete,
);

/// Doble del repositorio: responde lo que el test indique y guarda los
/// pedidos.
class FakeMemoriesRepository implements MemoriesRepository {
  Future<MemoryPage> Function(String? cursor) onList = (_) async =>
      MemoryPage(items: [fakeMemory('m2'), fakeMemory('m1')], nextCursor: null);
  Future<Memory> Function(String memoryId) onGet = (id) async => fakeMemory(id);
  Future<Memory> Function(String title, List<MemoryItem> items) onGenerate = (
    title,
    _,
  ) async => fakeMemory('nuevo', title: title, status: MemoryStatus.generating);
  Future<void> Function(String memoryId) onDelete = (_) async {};
  Future<ApiFile> Function(int position) onDownload = (_) async =>
      (bytes: Uint8List.fromList([1, 2, 3]), contentType: 'image/jpeg');

  /// Lo que traen las imágenes: vacío (fallan) salvo que el test ponga
  /// `onePixelPng`.
  Uint8List? imageBytes;

  final listCalls = <(String, String?)>[];
  final getCalls = <String>[];
  final generateCalls = <(String, String, List<MemoryItem>)>[];
  final deleteCalls = <(String, String)>[];
  final downloadCalls = <(String, int)>[];

  @override
  Future<MemoryPage> list(String albumId, {String? cursor}) {
    listCalls.add((albumId, cursor));
    return onList(cursor);
  }

  @override
  Future<Memory> get(String albumId, String memoryId) {
    getCalls.add(memoryId);
    return onGet(memoryId);
  }

  @override
  Future<Memory> generate(
    String albumId,
    String title,
    List<MemoryItem> items,
  ) {
    generateCalls.add((albumId, title, items));
    return onGenerate(title, items);
  }

  @override
  Future<void> delete(String albumId, String memoryId) {
    deleteCalls.add((albumId, memoryId));
    return onDelete(memoryId);
  }

  @override
  Future<ApiFile> downloadPage(String albumId, String memoryId, int position) {
    downloadCalls.add((memoryId, position));
    return onDownload(position);
  }

  @override
  ImageProvider page(String albumId, String memoryId, int position) =>
      FakeImage('$memoryId/pages/$position', imageBytes);

  @override
  ImageProvider thumbnail(String albumId, String memoryId, int position) =>
      FakeImage('$memoryId/pages/$position/thumbnail', imageBytes);
}
