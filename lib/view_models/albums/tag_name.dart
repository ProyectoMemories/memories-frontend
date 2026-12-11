/// Nombre de una etiqueta antes de mandarlo (RN-73, design.md §8.1). Es una
/// guía para responder rápido: la regla final la decide la API.
library;

import '../../repositories/album.dart';

/// Largo máximo de una etiqueta (RN-41).
const maxTagLength = 50;

/// Etiquetas que puede tener un álbum (RN-75, D95).
const maxTagsPerAlbum = 10;

final _tagPattern = RegExp(r'^[\p{L}\p{Nd}_]+$', unicode: true);

/// Sin espacios a los lados, sin `#` al inicio y en minúsculas:
/// `#Cusco` → `cusco`.
String normalizeTag(String text) {
  final trimmed = text.trim();
  final withoutHash = trimmed.startsWith('#') ? trimmed.substring(1) : trimmed;
  return withoutHash.toLowerCase();
}

/// Letras, dígitos o `_`, de 1 a [maxTagLength] caracteres. Espera el texto
/// ya normalizado.
bool isValidTag(String name) =>
    name.runes.length <= maxTagLength && _tagPattern.hasMatch(name);

/// El álbum ya tiene [maxTagsPerAlbum] etiquetas: no se ofrece agregar otra.
bool isTagLimitReached(List<AlbumTag> tags) => tags.length >= maxTagsPerAlbum;
