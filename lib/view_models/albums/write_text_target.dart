import '../../repositories/photo.dart';

/// Qué se escribe en "Un texto para el álbum" (P4, design.md §18.4).
sealed class WriteTextTarget {
  const WriteTextTarget(this.albumId);

  final String albumId;

  /// El texto que ya tenía; vacío si es nuevo.
  String get original;
}

/// Un texto suelto nuevo (HU-40).
class NewStandaloneText extends WriteTextTarget {
  const NewStandaloneText(super.albumId);

  @override
  String get original => '';

  @override
  bool operator ==(Object other) =>
      other is NewStandaloneText && other.albumId == albumId;

  @override
  int get hashCode => Object.hash(NewStandaloneText, albumId);
}

/// Corregir un texto suelto propio (HU-43, RN-90).
class EditStandaloneText extends WriteTextTarget {
  const EditStandaloneText(super.albumId, this.text);

  final Description text;

  @override
  String get original => text.text;

  @override
  bool operator ==(Object other) =>
      other is EditStandaloneText &&
      other.albumId == albumId &&
      other.text.id == text.id;

  @override
  int get hashCode => Object.hash(EditStandaloneText, albumId, text.id);
}

/// El texto de una foto: escribirlo, corregirlo o reemplazarlo (HU-42,
/// RN-91). Siempre por `PUT`.
class TextOnPhoto extends WriteTextTarget {
  const TextOnPhoto(super.albumId, this.photo);

  final Photo photo;

  @override
  String get original => photo.description?.text ?? '';

  @override
  bool operator ==(Object other) =>
      other is TextOnPhoto &&
      other.albumId == albumId &&
      other.photo.id == photo.id;

  @override
  int get hashCode => Object.hash(TextOnPhoto, albumId, photo.id);
}
