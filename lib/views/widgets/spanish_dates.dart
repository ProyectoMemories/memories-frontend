/// Meses por nombre. La app solo está en español.
const spanishMonths = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// "17 de mayo de 2000".
String longDate(DateTime date) =>
    '${date.day} de ${spanishMonths[date.month - 1]} de ${date.year}';
