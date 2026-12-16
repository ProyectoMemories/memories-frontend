/// Fotos de un álbum sin tipos del cliente generado (CLAUDE.md §7,
/// design.md §12.2).
library;

import 'dart:typed_data';

import 'album.dart';

/// Fecha de una foto: año y mes siempre, el día solo si se sabe (RN-81).
class PhotoDate {
  const PhotoDate(this.year, this.month, [this.day]);

  final int year;
  final int month;
  final int? day;

  /// Se compara con lo que se sabe: sin día, basta con que el mes no haya
  /// empezado todavía.
  bool isFuture(DateTime now) {
    if (year != now.year) return year > now.year;
    if (month != now.month) return month > now.month;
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

class Photo {
  const Photo({
    required this.id,
    required this.takenOn,
    required this.width,
    required this.height,
    required this.uploadedBy,
    required this.createdAt,
  });

  final String id;

  /// Lleva el día solo si quien la subió lo eligió (`day_known`).
  final PhotoDate takenOn;
  final int width;
  final int height;

  /// Null si la cuenta que la subió ya no existe.
  final AlbumOwner? uploadedBy;
  final DateTime createdAt;
}

class PhotoPage {
  const PhotoPage({required this.items, required this.nextCursor});

  final List<Photo> items;

  /// Para pedir la página siguiente; null en la última.
  final String? nextCursor;
}

/// Una imagen elegida en el teléfono o la PC, lista para subir.
class PickedPhoto {
  const PickedPhoto({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}
