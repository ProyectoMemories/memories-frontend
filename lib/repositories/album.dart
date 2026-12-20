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

/// Etiqueta de un álbum (RF-29). [removable] lo decide la API: el dueño
/// quita cualquiera; el editor, solo las que puso (RN-72).
class AlbumTag {
  const AlbumTag(this.name, {required this.removable});

  final String name;
  final bool removable;

  @override
  bool operator ==(Object other) =>
      other is AlbumTag && other.name == name && other.removable == removable;

  @override
  int get hashCode => Object.hash(name, removable);
}

/// El dueño de un álbum, para "COMPARTIDOS CONMIGO" (A3b). Sin correo.
class AlbumOwner {
  const AlbumOwner({
    required this.firstName,
    required this.paternalSurname,
    required this.username,
  });

  final String firstName;
  final String paternalSurname;
  final String username;

  String get fullName => '$firstName $paternalSurname';
}

/// Portada del álbum (RF-06, D98): una foto del álbum o una imagen subida
/// solo para la portada.
class AlbumCover {
  const AlbumCover.photo(String this.photoId);

  const AlbumCover.upload() : photoId = null;

  /// La foto elegida; null si la portada es una imagen subida.
  final String? photoId;

  @override
  bool operator ==(Object other) =>
      other is AlbumCover && other.photoId == photoId;

  @override
  int get hashCode => photoId.hashCode;
}

/// En qué orden se ven las fotos del álbum (RF-34, RN-87). Es del álbum:
/// lo elige el dueño y todos lo ven igual.
enum PhotoOrder {
  takenDesc('Fecha de la foto: más recientes primero', 'Más recientes'),
  takenAsc('Fecha de la foto: más antiguas primero', 'Más antiguas'),
  uploadedDesc('Últimas subidas primero', 'Últimas subidas'),
  custom('Personalizado', 'Personalizado');

  const PhotoOrder(this.label, this.shortLabel);

  /// En la hoja "Ordenar fotos".
  final String label;

  /// Junto a "FOTOS".
  final String shortLabel;
}

class Album {
  const Album({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.dates,
    required this.role,
    this.tags = const [],
    this.owner,
    this.cover,
    this.photoOrder = PhotoOrder.takenDesc,
  });

  final String id;
  final String name;
  final AlbumCategory category;
  final String? description;
  final AlbumDates? dates;
  final AlbumRole role;

  /// En orden alfabético. Vacía en los álbumes de la lista, que no la traen.
  final List<AlbumTag> tags;

  /// Solo en la lista de Inicio; el álbum abierto no lo trae (design §11.1).
  final AlbumOwner? owner;

  /// Null si no tiene portada: se ve el color de la categoría.
  final AlbumCover? cover;

  /// La lista de Inicio no lo trae: ahí queda el de por defecto.
  final PhotoOrder photoOrder;

  bool get isOwner => role == AlbumRole.owner;

  /// Dueño o editor (RN-05). Solo decide si se ve el botón: decide la API.
  bool get canTag => role != AlbumRole.viewer;

  /// Dueño o editor suben fotos (RN-05, HU-17). Igual: decide la API.
  bool get canUpload => role != AlbumRole.viewer;

  Album withTags(List<AlbumTag> tags) => Album(
    id: id,
    name: name,
    category: category,
    description: description,
    dates: dates,
    role: role,
    tags: tags,
    owner: owner,
    cover: cover,
    photoOrder: photoOrder,
  );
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
  const AlbumChanges({
    this.name,
    this.category,
    this.description,
    this.dates,
    this.photoOrder,
  });

  final String? name;
  final AlbumCategory? category;
  final ({String? value})? description;
  final ({AlbumDates? value})? dates;

  /// Solo el dueño lo cambia (RN-87).
  final PhotoOrder? photoOrder;

  bool get isEmpty =>
      name == null &&
      category == null &&
      description == null &&
      dates == null &&
      photoOrder == null;
}
