/// Textos del álbum (A5, RF-10) sin tipos del cliente generado (CLAUDE.md
/// §7, design.md §18.2). En la app se llaman "textos": "descripción" es la
/// del álbum (A1).
library;

import 'album.dart';

class Description {
  const Description({
    required this.id,
    required this.text,
    required this.writtenBy,
    required this.createdAt,
    required this.updatedAt,
    this.photoId,
    this.canChange = false,
    this.canDelete = false,
  });

  final String id;

  /// Null si es un texto suelto.
  final String? photoId;
  final String text;

  /// Null si la cuenta que lo escribió ya no existe (RN-15).
  final AlbumOwner? writtenBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Los decide la API (RN-90, RN-91, RN-54): solo muestran u ocultan
  /// botones.
  final bool canChange;
  final bool canDelete;
}

class DescriptionPage {
  const DescriptionPage({required this.items, required this.nextCursor});

  final List<Description> items;

  /// Para pedir la página siguiente; null en la última.
  final String? nextCursor;
}
