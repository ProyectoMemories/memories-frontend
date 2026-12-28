import '../../repositories/albums_repository.dart';
import '../widgets/spanish_dates.dart';

/// Fecha del álbum como la muestra el mockup: "12 mar 2026",
/// "12–16 mar 2026", "28 feb – 3 mar 2026" o "28 dic 2025 – 2 ene 2026".
String albumDatesText(AlbumDates dates) {
  final start = dates.start;
  final end = dates.end;
  if (end == null) return _short(start);
  if (start.year != end.year) return '${_short(start)} – ${_short(end)}';
  if (start.month != end.month) {
    return '${_dayMonth(start)} – ${_short(end)}';
  }
  return '${start.day}–${_short(end)}';
}

/// La misma fecha para el lector de pantalla, sin abreviaturas:
/// "del 12 al 16 de marzo de 2026".
String albumDatesSpoken(AlbumDates dates) {
  final start = dates.start;
  final end = dates.end;
  if (end == null) return longDate(start);
  if (start.year != end.year) {
    return 'del ${longDate(start)} al ${longDate(end)}';
  }
  if (start.month != end.month) {
    return 'del ${start.day} de ${spanishMonths[start.month - 1]} '
        'al ${longDate(end)}';
  }
  return 'del ${start.day} al ${longDate(end)}';
}

String _short(DateTime date) => shortDate(date);

/// Un día como en el mockup: "12 mar 2026" (también los textos, A5).
String shortDate(DateTime date) => '${_dayMonth(date)} ${date.year}';

String _dayMonth(DateTime date) =>
    '${date.day} ${spanishMonths[date.month - 1].substring(0, 3)}';
