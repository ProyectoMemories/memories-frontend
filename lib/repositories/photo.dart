/// Fotos de un álbum sin tipos del cliente generado (CLAUDE.md §7,
/// design.md §12.2).
library;

import 'dart:typed_data';

import 'album.dart';
import 'description.dart';

export 'description.dart';

/// Fecha de una foto: el año siempre; el mes y el día solo si se saben
/// (RN-85). Un día sin mes no existe.
class PhotoDate {
  const PhotoDate(this.year, [this.month, this.day])
    : assert(day == null || month != null, 'Un día pide su mes');

  final int year;
  final int? month;
  final int? day;

  /// Se compara con lo que se sabe: "2026" no es futuro en 2026, y sin día
  /// basta con que el mes no haya empezado todavía.
  bool isFuture(DateTime now) {
    if (year != now.year) return year > now.year;
    final knownMonth = month;
    if (knownMonth == null) return false;
    if (knownMonth != now.month) return knownMonth > now.month;
    return day != null && day! > now.day;
  }

  @override
  bool operator ==(Object other) =>
      other is PhotoDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'PhotoDate($year, $month, $day)';
}

/// Dónde se tomó una foto (RF-18): las tres cosas juntas o nada (RN-84).
class PhotoLocation {
  const PhotoLocation(this.name, this.latitude, this.longitude);

  /// Lo que se guarda: el nombre corto con la región ("Machu Picchu, Cusco").
  final String name;
  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is PhotoLocation &&
      other.name == name &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(name, latitude, longitude);

  @override
  String toString() => 'PhotoLocation($name, $latitude, $longitude)';
}

class Photo {
  const Photo({
    required this.id,
    required this.takenOn,
    required this.width,
    required this.height,
    required this.uploadedBy,
    required this.createdAt,
    this.location,
    this.description,
  });

  final String id;

  /// Lleva el mes y el día solo si se saben (`date_precision`).
  final PhotoDate takenOn;
  final int width;
  final int height;

  /// Null si la cuenta que la subió ya no existe.
  final AlbumOwner? uploadedBy;
  final DateTime createdAt;

  /// Null si nadie le puso lugar.
  final PhotoLocation? location;

  /// Su texto (A5, HU-42); null si no tiene.
  final Description? description;

  /// La foto con la fecha y el lugar que devolvió la API al editarla.
  Photo withDetails(PhotoDate takenOn, PhotoLocation? location) => Photo(
    id: id,
    takenOn: takenOn,
    width: width,
    height: height,
    uploadedBy: uploadedBy,
    createdAt: createdAt,
    location: location,
    description: description,
  );

  /// La foto con su texto nuevo, o sin texto si [description] es null.
  Photo withDescription(Description? description) => Photo(
    id: id,
    takenOn: takenOn,
    width: width,
    height: height,
    uploadedBy: uploadedBy,
    createdAt: createdAt,
    location: location,
    description: description,
  );
}

/// Lo que cambia al editar una foto (HU-24): solo va lo que no es null, y el
/// lugar solo si [locationChanged] (con [location] null se quita).
class PhotoChanges {
  const PhotoChanges({this.date, this.location, this.locationChanged = false});

  final PhotoDate? date;
  final PhotoLocation? location;
  final bool locationChanged;

  bool get isEmpty => date == null && !locationChanged;
}

class PhotoPage {
  const PhotoPage({required this.items, required this.nextCursor});

  final List<Photo> items;

  /// Para pedir la página siguiente; null en la última.
  final String? nextCursor;
}

/// Una imagen elegida en el teléfono o la PC, lista para subir.
class PickedPhoto {
  const PickedPhoto({required this.name, required this.bytes, this.takenOn});

  final String name;
  final Uint8List bytes;

  /// La fecha de toma que trae la foto, sin revisar si es futura (HU-25).
  final PhotoDate? takenOn;
}
