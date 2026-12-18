import '../../repositories/photo.dart';
import '../widgets/spanish_dates.dart';

/// Fecha de una foto con lo que se sabe (RN-85): "12 de marzo de 2026",
/// "marzo de 2026" o "2026". La etiqueta de "Foto" la pone en mayúsculas con
/// [photoDateLabel]; el lector de pantalla lee este texto.
String photoDateText(PhotoDate date) {
  final month = date.month;
  if (month == null) return '${date.year}';
  final monthYear = '${spanishMonths[month - 1]} de ${date.year}';
  final day = date.day;
  return day == null ? monthYear : '$day de $monthYear';
}

/// "12 DE MARZO DE 2026", como las demás etiquetas (design §12.1).
String photoDateLabel(PhotoDate date) => photoDateText(date).toUpperCase();

/// Para el lector de pantalla: "Foto del 12 de marzo de 2026", "Foto de
/// marzo de 2026" o "Foto de 2026".
String photoSpokenLabel(PhotoDate date) =>
    '${date.day == null ? 'Foto de' : 'Foto del'} ${photoDateText(date)}';
