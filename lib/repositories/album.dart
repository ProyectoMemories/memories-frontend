/// Álbumes sin tipos del cliente generado (CLAUDE.md §7, design.md §2).
library;

/// Categorías base de RN-22, con su texto en la app.
enum AlbumBaseCategory {
  family('Familia'),
  friends('Amigos'),
  partner('Pareja'),
  travel('Viajes'),
  celebrations('Celebraciones'),
  studies('Estudios'),
  work('Trabajo'),
  personal('Personal');

  const AlbumBaseCategory(this.label);

  final String label;
}

/// Una categoría base **o** una personalizada, nunca las dos (RN-22, RN-63).
class AlbumCategory {
  const AlbumCategory.base(AlbumBaseCategory this.base) : custom = null;

  const AlbumCategory.custom(String this.custom) : base = null;

  final AlbumBaseCategory? base;
  final String? custom;

  String get label => base?.label ?? custom!;

  @override
  bool operator ==(Object other) =>
      other is AlbumCategory && other.base == base && other.custom == custom;

  @override
  int get hashCode => Object.hash(base, custom);
}

/// Un día ([end] null) o un rango (RN-25). Solo importan año, mes y día.
class AlbumDates {
  AlbumDates(DateTime start, [DateTime? end])
    : start = _day(start),
      end = end == null || _day(end) == _day(start) ? null : _day(end);

  final DateTime start;
  final DateTime? end;

  static DateTime _day(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  @override
  bool operator ==(Object other) =>
      other is AlbumDates && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Rol de quien mira el álbum (RN-03).
enum AlbumRole {
  owner('Dueño'),
  editor('Editor'),
  viewer('Lector');

  const AlbumRole(this.label);

  final String label;
}

class Album {
  const Album({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.dates,
    required this.role,
  });

  final String id;
  final String name;
  final AlbumCategory category;
  final String? description;
  final AlbumDates? dates;
  final AlbumRole role;

  bool get isOwner => role == AlbumRole.owner;
}

class AlbumPage {
  const AlbumPage({required this.items, required this.nextCursor});

  final List<Album> items;

  /// Para pedir la página siguiente; null en la última.
  final String? nextCursor;
}

/// Lo que se manda al crear un álbum.
class AlbumDraft {
  const AlbumDraft({
    required this.name,
    required this.category,
    this.description,
    this.dates,
  });

  final String name;
  final AlbumCategory category;
  final String? description;
  final AlbumDates? dates;
}

/// Lo que cambia al editar. Un campo null no se manda. Descripción y fecha
/// van envueltas para distinguir "no cambia" (null) de "quitarla"
/// (`(value: null)`), como `ProfileChanges`.
class AlbumChanges {
  const AlbumChanges({this.name, this.category, this.description, this.dates});

  final String? name;
  final AlbumCategory? category;
  final ({String? value})? description;
  final ({AlbumDates? value})? dates;

  bool get isEmpty =>
      name == null && category == null && description == null && dates == null;
}
