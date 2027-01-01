import 'album.dart' show AlbumOwner;

/// Cómo sale el archivo (RF-12, RN-57): lo decide la API según haya textos.
enum MemoryType { collage, book }

/// Dónde va la generación (HU-04): la API arma las páginas en segundo plano.
enum MemoryStatus { generating, ready, failed }

/// Un recuerdo del álbum (M1, design.md §5). Inmutable (RN-58).
class Memory {
  const Memory({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.generatedAt,
    required this.createdBy,
    required this.pageCount,
    required this.photoCount,
    required this.textCount,
    required this.canDelete,
  });

  final String id;
  final String title;
  final MemoryType type;
  final MemoryStatus status;
  final DateTime generatedAt;

  /// Null si la cuenta ya no existe (RN-15).
  final AlbumOwner? createdBy;

  /// 0 mientras se genera o si falló.
  final int pageCount;
  final int photoCount;
  final int textCount;

  /// El dueño, o quien lo generó si sigue en el álbum (RN-33). Solo decide si
  /// se ve "Eliminar": decide la API.
  final bool canDelete;

  bool get isReady => status == MemoryStatus.ready;
  bool get isGenerating => status == MemoryStatus.generating;
}

class MemoryPage {
  const MemoryPage({required this.items, required this.nextCursor});

  final List<Memory> items;

  /// Para pedir la página siguiente; null en la última.
  final String? nextCursor;
}

/// Un elemento del recuerdo, en el orden elegido (RN-56, D37).
sealed class MemoryItem {
  const MemoryItem();
}

/// Una foto, con su texto o sin él ("Quitar texto").
final class PhotoItem extends MemoryItem {
  const PhotoItem(this.photoId, {required this.withText});

  final String photoId;
  final bool withText;
}

/// Un texto suelto del álbum.
final class TextItem extends MemoryItem {
  const TextItem(this.descriptionId);

  final String descriptionId;
}
