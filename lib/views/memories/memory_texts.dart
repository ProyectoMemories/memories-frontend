import '../../repositories/memories_repository.dart';
import '../albums/album_dates_text.dart';

/// "Libro · 4 páginas", "Collage · 6 fotos" o lo que pasa mientras tanto
/// (HU-01).
String memoryKindText(Memory memory) {
  final kind = memory.type == MemoryType.book ? 'Libro' : 'Collage';
  return switch (memory.status) {
    MemoryStatus.generating => '$kind · generándose',
    MemoryStatus.failed => '$kind · no se pudo generar',
    MemoryStatus.ready when memory.type == MemoryType.book =>
      '$kind · ${_count(memory.pageCount, 'página', 'páginas')}',
    MemoryStatus.ready =>
      '$kind · ${_count(memory.photoCount, 'foto', 'fotos')}',
  };
}

/// Quién lo generó, en la tarjeta: "Tú", "Ana Ríos" o "Una cuenta
/// eliminada" (RN-15).
String memoryAuthor(Memory memory, String? me) => switch (memory.createdBy) {
  null => 'Una cuenta eliminada',
  final author when author.username == me => 'Tú',
  final author => author.fullName,
};

/// "Tú · 22 oct 2026". El día es el de la persona que mira.
String memoryAuthorAndDate(Memory memory, String? me) =>
    '${memoryAuthor(memory, me)} · ${shortDate(memory.generatedAt.toLocal())}';

/// Bajo el título del visor: "Generado el 22 oct 2026 por ti" (HU-05).
String memoryGeneratedText(Memory memory, String? me) {
  final by = switch (memory.createdBy) {
    null => 'una cuenta eliminada',
    final author when author.username == me => 'ti',
    final author => author.fullName,
  };
  return 'Generado el ${shortDate(memory.generatedAt.toLocal())} por $by';
}

String _count(int count, String one, String many) =>
    '$count ${count == 1 ? one : many}';
