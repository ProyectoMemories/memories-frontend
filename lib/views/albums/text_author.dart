import '../../repositories/descriptions_repository.dart';
import 'album_dates_text.dart';

/// Quién escribió un texto (HU-41, HU-42), como "Subida por" en las fotos.
String textAuthor(Description text, String? me) => switch (text.writtenBy) {
  null => 'Escrito por una cuenta eliminada',
  final author when author.username == me => 'Escrito por ti',
  final author => 'Escrito por ${author.fullName}',
};

/// Quién y cuándo, en la tarjeta del texto suelto: "Escrito por ti · 12 mar
/// 2026". El día es el de la persona que mira.
String textAuthorAndDate(Description text, String? me) =>
    '${textAuthor(text, me)} · ${shortDate(text.createdAt.toLocal())}';
