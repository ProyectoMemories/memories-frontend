import 'package:flutter/foundation.dart';

import '../../repositories/albums_repository.dart';

/// Opciones de "FECHA · opcional" (HU-02).
enum AlbumDateMode {
  none('Sin fecha'),
  day('Un día'),
  range('Rango');

  const AlbumDateMode(this.label);

  final String label;
}

/// Lo que está escrito y elegido en el formulario del álbum, tal cual.
@immutable
class AlbumInput {
  const AlbumInput({
    this.name = '',
    this.baseCategory,
    this.isCustomCategory = false,
    this.customCategory = '',
    this.dateMode = AlbumDateMode.none,
    this.dateStart,
    this.dateEnd,
    this.description = '',
  });

  /// El formulario de "Editar álbum" arranca con los datos del álbum.
  factory AlbumInput.fromAlbum(Album album) {
    final dates = album.dates;
    return AlbumInput(
      name: album.name,
      baseCategory: album.category.base,
      isCustomCategory: album.category.custom != null,
      customCategory: album.category.custom ?? '',
      dateMode: dates == null
          ? AlbumDateMode.none
          : dates.end == null
          ? AlbumDateMode.day
          : AlbumDateMode.range,
      dateStart: dates?.start,
      dateEnd: dates?.end,
      description: album.description ?? '',
    );
  }

  final String name;

  /// La categoría base elegida; no cuenta si [isCustomCategory].
  final AlbumBaseCategory? baseCategory;
  final bool isCustomCategory;
  final String customCategory;
  final AlbumDateMode dateMode;
  final DateTime? dateStart;

  /// Solo cuenta en [AlbumDateMode.range].
  final DateTime? dateEnd;
  final String description;

  AlbumInput copyWith({
    String? name,
    AlbumBaseCategory? baseCategory,
    bool? isCustomCategory,
    String? customCategory,
    AlbumDateMode? dateMode,
    DateTime? dateStart,
    DateTime? dateEnd,
    String? description,
  }) => AlbumInput(
    name: name ?? this.name,
    baseCategory: baseCategory ?? this.baseCategory,
    isCustomCategory: isCustomCategory ?? this.isCustomCategory,
    customCategory: customCategory ?? this.customCategory,
    dateMode: dateMode ?? this.dateMode,
    dateStart: dateStart ?? this.dateStart,
    dateEnd: dateEnd ?? this.dateEnd,
    description: description ?? this.description,
  );

  /// La categoría que se guardaría, o null si falta.
  AlbumCategory? get category {
    if (isCustomCategory) {
      final custom = customCategory.trim();
      return custom.isEmpty ? null : AlbumCategory.custom(custom);
    }
    final base = baseCategory;
    return base == null ? null : AlbumCategory.base(base);
  }

  /// La fecha que se guardaría. Solo vale si el formulario ya es válido.
  AlbumDates? get dates => switch ((dateMode, dateStart)) {
    (AlbumDateMode.none, _) || (_, null) => null,
    (AlbumDateMode.day, final start?) => AlbumDates(start),
    (AlbumDateMode.range, final start?) => AlbumDates(start, dateEnd),
  };

  /// Descripción sin espacios a los lados; vacía es "sin descripción".
  String? get cleanDescription {
    final text = description.trim();
    return text.isEmpty ? null : text;
  }
}
