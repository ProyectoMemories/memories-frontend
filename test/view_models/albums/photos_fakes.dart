// Dobles de fotos compartidos por los tests (sin `main`, para no importar un
// archivo de tests desde otro).
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/photo_picker.dart';
import 'package:memories/repositories/photo_saver.dart';
import 'package:memories/repositories/photos_repository.dart';

Photo fakePhoto(
  String id, {
  PhotoDate takenOn = const PhotoDate(2026, 3, 12),
  String? by = 'ana.rios',
  DateTime? createdAt,
  PhotoLocation? location,
  Description? description,
}) => Photo(
  id: id,
  takenOn: takenOn,
  width: 4000,
  height: 3000,
  uploadedBy: by == null
      ? null
      : AlbumOwner(firstName: 'Ana', paternalSurname: 'Ríos', username: by),
  createdAt: createdAt ?? DateTime.utc(2026, 12, 15),
  location: location,
  description: description,
);

const fakeCusco = PhotoLocation('Machu Picchu, Cusco', -13.163141, -72.544963);

PickedPhoto fakePicked(String name, {PhotoDate? takenOn}) => PickedPhoto(
  name: name,
  bytes: Uint8List.fromList([1, 2, 3]),
  takenOn: takenOn,
);

/// PNG de 1 × 1 píxel, para las imágenes que el test quiere ver cargadas.
final onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

/// Imagen de prueba: una clave por ruta, sin red. Sin [bytes] no se puede
/// decodificar, como una imagen que falla.
class FakeImage extends MemoryImage {
  FakeImage(this.path, [Uint8List? bytes]) : super(bytes ?? Uint8List(0));

  final String path;

  @override
  bool operator ==(Object other) => other is FakeImage && other.path == path;

  @override
  int get hashCode => path.hashCode;
}

/// Doble del repositorio: responde lo que el test indique y guarda los
/// pedidos.
class FakePhotosRepository implements PhotosRepository {
  Future<PhotoPage> Function(String? cursor) onPhotos = (_) async =>
      PhotoPage(items: [fakePhoto('f2'), fakePhoto('f1')], nextCursor: null);
  Future<Photo> Function(PickedPhoto photo, PhotoDate date) onUpload = (
    photo,
    date,
  ) async => fakePhoto('subida-${photo.name}', takenOn: date);

  /// Por defecto devuelve la foto con la fecha y el lugar pedidos.
  Future<Photo> Function(String photoId, PhotoChanges changes) onUpdate =
      (photoId, changes) async => fakePhoto(
        photoId,
        takenOn: changes.date ?? const PhotoDate(2026, 3, 12),
        location: changes.location,
      );
  Future<void> Function(String photoId) onDelete = (_) async {};
  Future<Album> Function(String photoId) onSetCover = (photoId) async =>
      throw UnimplementedError('onSetCover');
  Future<Album> Function(PickedPhoto photo) onUploadCover = (_) async =>
      throw UnimplementedError('onUploadCover');
  Future<void> Function() onRemoveCover = () async {};
  Future<void> Function(List<String> photoIds) onArrange = (_) async {};
  Future<ApiFile> Function(String photoId) onDownload = (_) async =>
      (bytes: Uint8List.fromList([1, 2, 3]), contentType: 'image/jpeg');

  /// Lo que traen las imágenes: vacío (fallan) salvo que el test ponga
  /// [onePixelPng].
  Uint8List? imageBytes;

  final List<(String, String?)> photoCalls = [];
  final List<(String, PickedPhoto, PhotoDate, PhotoLocation?)> uploads = [];
  final List<(String, String, PhotoChanges)> updates = [];
  final List<(String, String)> deletes = [];
  final List<(String, String)> coverChoices = [];
  final List<(String, PickedPhoto)> coverUploads = [];
  final List<String> coverRemovals = [];
  final List<(String, List<String>)> arrangements = [];
  final List<(String, String)> downloads = [];

  @override
  Future<PhotoPage> photos(String albumId, {String? cursor}) {
    photoCalls.add((albumId, cursor));
    return onPhotos(cursor);
  }

  @override
  Future<Photo> upload(
    String albumId,
    PickedPhoto photo,
    PhotoDate date, {
    PhotoLocation? location,
  }) async {
    uploads.add((albumId, photo, date, location));
    final uploaded = await onUpload(photo, date);
    return uploaded.withDetails(uploaded.takenOn, location);
  }

  @override
  Future<Photo> update(String albumId, String photoId, PhotoChanges changes) {
    updates.add((albumId, photoId, changes));
    return onUpdate(photoId, changes);
  }

  @override
  Future<ApiFile> download(String albumId, String photoId) {
    downloads.add((albumId, photoId));
    return onDownload(photoId);
  }

  @override
  Future<void> delete(String albumId, String photoId) {
    deletes.add((albumId, photoId));
    return onDelete(photoId);
  }

  @override
  Future<Album> setCover(String albumId, String photoId) {
    coverChoices.add((albumId, photoId));
    return onSetCover(photoId);
  }

  @override
  Future<Album> uploadCover(String albumId, PickedPhoto photo) {
    coverUploads.add((albumId, photo));
    return onUploadCover(photo);
  }

  @override
  Future<void> removeCover(String albumId) {
    coverRemovals.add(albumId);
    return onRemoveCover();
  }

  @override
  Future<void> arrange(String albumId, List<String> photoIds) {
    arrangements.add((albumId, photoIds));
    return onArrange(photoIds);
  }

  @override
  ImageProvider thumbnail(String albumId, String photoId) =>
      FakeImage('$albumId/$photoId/thumbnail', imageBytes);

  @override
  ImageProvider file(String albumId, String photoId) =>
      FakeImage('$albumId/$photoId/file');

  @override
  ImageProvider cover(String albumId) =>
      FakeImage('$albumId/cover', imageBytes);
}

/// Doble de [PhotoPicker]: devuelve lo que el test ponga en [many] y [one].
class FakePhotoPicker implements PhotoPicker {
  List<PickedPhoto> many = [];
  PickedPhoto? one;

  /// Nombres de archivos que no son JPEG, PNG ni WebP.
  List<String> rejected = [];

  /// Se eligieron más que el límite (en web el selector no lo respeta).
  bool tooMany = false;
  final List<int> limits = [];
  int oneCalls = 0;

  @override
  Future<PhotoPick> pickMany({int limit = PhotoPicker.maxPerBatch}) {
    limits.add(limit);
    return Future.value(PhotoPick(many, rejected, tooMany));
  }

  @override
  Future<PhotoPick> pickOne() {
    oneCalls++;
    return Future.value(PhotoPick([?one], rejected));
  }
}

/// Doble de [PhotoSaver]: guarda lo que le piden, o lanza [error].
class FakePhotoSaver implements PhotoSaver {
  FakePhotoSaver({this.savesToGallery = true});

  @override
  final bool savesToGallery;

  Object? error;
  final List<(Uint8List, String, String?)> saved = [];

  @override
  Future<void> save(Uint8List bytes, String fileName, String? contentType) {
    if (error case final error?) return Future.error(error);
    saved.add((bytes, fileName, contentType));
    return Future.value();
  }
}
