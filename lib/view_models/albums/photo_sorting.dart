import '../../repositories/album.dart';
import '../../repositories/photo.dart';

/// El mismo orden que la API para cada modo (RN-87, backend design §14), para
/// poner en su lugar una foto subida o editada sin volver a pedir todo.
/// Negativo si `a` va antes.
///
/// Null en "Personalizado": la API no manda la posición, así que la app no
/// puede calcularla. Las fotos se dejan donde llegaron y las nuevas van al
/// final (RN-88).
Comparator<Photo>? photoComparator(PhotoOrder order) => switch (order) {
  PhotoOrder.takenDesc => (a, b) => _byDate(b, a),
  PhotoOrder.takenAsc => _byDate,
  PhotoOrder.uploadedDesc => (a, b) => _byUpload(b, a),
  PhotoOrder.custom => null,
};

// Fecha (enero y día 1 si no se saben), subida e id, de más viejo a más
// nuevo.
int _byDate(Photo a, Photo b) {
  final byDate = _day(a).compareTo(_day(b));
  return byDate != 0 ? byDate : _byUpload(a, b);
}

int _byUpload(Photo a, Photo b) {
  final byUpload = a.createdAt.compareTo(b.createdAt);
  return byUpload != 0 ? byUpload : a.id.compareTo(b.id);
}

DateTime _day(Photo photo) {
  final date = photo.takenOn;
  return DateTime.utc(date.year, date.month ?? 1, date.day ?? 1);
}
