import 'package:flutter/foundation.dart';

import '../../repositories/photo.dart';
import '../../repositories/photo_picker.dart';

/// Por qué no se subió una foto (HU-17, design.md §12.5).
enum UploadProblem {
  tooLarge('Pesa más de 5 MB.'),
  unsupportedType('No es JPEG, PNG ni WebP.'),
  invalidDate('Elige una fecha válida que no esté en el futuro.'),
  invalidLocation('Elige otro lugar para esta foto.'),
  failed('No se pudo subir. Intenta de nuevo.');

  const UploadProblem(this.message);

  final String message;
}

/// Una foto elegida, con su fecha, su lugar (opcional) y, si falló, el
/// motivo.
@immutable
class UploadItem {
  const UploadItem(
    this.photo,
    this.date, {
    this.location,
    this.problem,
    this.fromPhoto = false,
  });

  final PickedPhoto photo;
  final PhotoDate date;
  final PhotoLocation? location;
  final UploadProblem? problem;

  /// La fecha salió de la foto ("Desde la foto", HU-25).
  final bool fromPhoto;

  /// Elegir otra fecha la deja de tomar de la foto; confirmar la misma, no.
  UploadItem withDate(PhotoDate date) => date == this.date
      ? this
      : UploadItem(
          photo,
          date,
          location: location,
          // La fecha nueva puede arreglar ese motivo; los demás siguen.
          problem: problem == UploadProblem.invalidDate ? null : problem,
        );

  UploadItem withLocation(PhotoLocation? location) => UploadItem(
    photo,
    date,
    location: location,
    problem: problem == UploadProblem.invalidLocation ? null : problem,
    fromPhoto: fromPhoto,
  );

  UploadItem withProblem(UploadProblem problem) => UploadItem(
    photo,
    date,
    location: location,
    problem: problem,
    fromPhoto: fromPhoto,
  );
}

@immutable
class UploadPhotosState {
  const UploadPhotosState({
    this.items = const [],
    this.selected = 0,
    this.sameDate = true,
    this.samePlace = true,
    this.uploading,
    this.tooManyPicked = false,
    this.rejected = const [],
  });

  final List<UploadItem> items;

  /// La foto de la tira que se está viendo.
  final int selected;

  /// "Usar esta fecha en las N fotos". Empieza desmarcada si alguna foto
  /// trajo su fecha (P5 de A4d).
  final bool sameDate;

  /// "Usar este lugar en las N fotos" (marcado al empezar).
  final bool samePlace;

  /// Mientras sube: cuál va (desde 1) y de cuántas ("Subiendo 2 de 3…").
  final ({int current, int total})? uploading;

  /// Se eligieron más de 20: se quedaron las primeras.
  final bool tooManyPicked;

  /// Archivos elegidos que no son JPEG, PNG ni WebP: no se agregaron.
  final List<String> rejected;

  bool get isUploading => uploading != null;

  UploadItem? get selectedItem =>
      selected < items.length ? items[selected] : null;

  /// Alguna ya falló: el botón dice "Reintentar N fotos".
  bool get isRetry => items.any((item) => item.problem != null);

  UploadPhotosState copyWith({
    List<UploadItem>? items,
    int? selected,
    bool? sameDate,
    bool? samePlace,
    ({int current, int total})? uploading,
    bool clearUploading = false,
    bool? tooManyPicked,
    List<String>? rejected,
  }) => UploadPhotosState(
    items: items ?? this.items,
    selected: selected ?? this.selected,
    sameDate: sameDate ?? this.sameDate,
    samePlace: samePlace ?? this.samePlace,
    uploading: clearUploading ? null : uploading ?? this.uploading,
    tooManyPicked: tooManyPicked ?? this.tooManyPicked,
    rejected: rejected ?? this.rejected,
  );
}

/// Cómo terminó "Subir": la vista decide si vuelve al álbum o se queda.
enum UploadOutcome {
  /// Todas subieron: vuelve al álbum, que muestra el aviso.
  allUploaded,

  /// Alguna falló: se queda con esas y muestra el aviso de [UploadResult].
  someFailed,

  /// 403 o 404: vuelve al álbum, que muestra el motivo.
  stopped,

  /// No hizo nada (ya estaba subiendo o no había fotos).
  ignored,
}

/// [notice] solo llega con [UploadOutcome.someFailed]: los demás avisos los
/// muestra el álbum.
typedef UploadResult = ({UploadOutcome outcome, String? notice});

/// Cuántas fotos se suben por vez (HU-17).
const maxPhotosPerUpload = PhotoPicker.maxPerBatch;

const maxPhotosNotice = 'Puedes subir hasta 20 fotos por vez.';

/// Por qué no se agregó un archivo elegido (RN-37), con su nombre; con
/// muchos, solo los tres primeros para que el aviso no ocupe la pantalla.
String rejectedPhotosNotice(List<String> names) {
  const reason = 'solo se aceptan fotos JPEG, PNG o WebP.';
  if (names.length == 1) return '«${names.single}» no se agregó: $reason';
  final shown = names.take(3).join(', ');
  final rest = names.length > 3 ? ' y ${names.length - 3} más' : '';
  return '${names.length} archivos no se agregaron ($shown$rest): $reason';
}

const uploadDeniedNotice = 'Solo el dueño y los editores pueden subir fotos.';

/// "3 fotos subidas al álbum" o "1 foto subida al álbum".
String uploadedNotice(int count) =>
    count == 1 ? '1 foto subida al álbum' : '$count fotos subidas al álbum';

/// Aviso cuando alguna falló: "Se subieron 2 de 3 fotos.".
String partialUploadNotice(int uploaded, int total) => uploaded == 0
    ? 'No se subió ninguna foto.'
    : 'Se subieron $uploaded de $total fotos.';
