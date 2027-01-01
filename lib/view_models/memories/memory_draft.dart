import 'package:flutter/foundation.dart';

import '../../repositories/memories_repository.dart';
import '../../repositories/photos_repository.dart';

/// Tope de fotos por recuerdo (RN-31). La API tiene el mismo y es la que manda.
const maxPhotosPerMemory = 10;

/// Hasta 100 caracteres sin contar los bordes (RN-36).
const maxMemoryTitleLength = 100;

/// Un elemento elegido, con lo que hace falta para mostrarlo en los pasos.
sealed class DraftEntry {
  const DraftEntry();

  String get id;

  /// Si aporta un texto: decide que salga un libro (RN-57).
  bool get hasText;

  MemoryItem toItem();
}

final class DraftPhoto extends DraftEntry {
  const DraftPhoto(this.photo, {required this.withText});

  final Photo photo;

  /// Con su texto, o sin él ("Quitar texto"). Solo true si la foto tiene uno.
  final bool withText;

  @override
  String get id => photo.id;

  @override
  bool get hasText => withText;

  @override
  MemoryItem toItem() => PhotoItem(photo.id, withText: withText);
}

final class DraftText extends DraftEntry {
  const DraftText(this.text);

  final Description text;

  @override
  String get id => text.id;

  @override
  bool get hasText => true;

  @override
  MemoryItem toItem() => TextItem(text.id);
}

enum DraftStep { choose, order }

/// Lo que se va armando en "Generar recuerdo" (HU-02 y HU-03, design.md §6).
@immutable
class MemoryDraft {
  const MemoryDraft({
    this.step = DraftStep.choose,
    this.entries = const [],
    this.title = '',
    this.photoLimitReached = false,
    this.isSending = false,
    this.errorMessage,
  });

  final DraftStep step;

  /// En el orden del recuerdo: el de la elección, y luego el que se arrastre.
  final List<DraftEntry> entries;
  final String title;

  /// Se tocó una foto más con 10 elegidas: la vista lo avisa.
  final bool photoLimitReached;
  final bool isSending;
  final String? errorMessage;

  int get photoCount => entries.whereType<DraftPhoto>().length;
  int get textCount => entries.whereType<DraftText>().length;
  bool get isFull => photoCount >= maxPhotosPerMemory;
  bool get isEmpty => entries.isEmpty;

  /// El número que se ve sobre lo elegido, o null. Las fotos se cuentan
  /// entre las fotos y los textos entre los textos, como en las dos listas
  /// del paso 2 (D110): la foto 2 del paso 1 es la foto 2 del paso 2.
  int? numberOf(String id) {
    final entry = entries.where((entry) => entry.id == id).firstOrNull;
    if (entry == null) return null;
    final group = entry is DraftPhoto ? photos : texts;
    return group.indexWhere((other) => other.id == id) + 1;
  }

  /// Con algún texto es un libro; solo fotos sin texto, un collage (RN-57).
  MemoryType get type => entries.any((entry) => entry.hasText)
      ? MemoryType.book
      : MemoryType.collage;

  /// Las fotos y los textos sueltos, cada grupo en su orden (D110).
  List<DraftPhoto> get photos => entries.whereType<DraftPhoto>().toList();
  List<DraftText> get texts => entries.whereType<DraftText>().toList();

  /// En un libro, una página por foto con los textos repartidos parejo; sin
  /// fotos, una por texto (RN-95). Si no caben, pueden ser más.
  int get minPages => switch (type) {
    MemoryType.collage => 1,
    MemoryType.book => photoCount > 0 ? photoCount : textCount,
  };

  /// Hay fotos y textos sueltos: el paso 2 dice con qué foto va cada texto.
  bool get textsJoinPhotos => photoCount > 0 && textCount > 0;

  /// Con qué foto (1 desde la primera) sale el texto suelto [textIndex], o
  /// null si no hay fotos. Como en la API: con F fotos y T textos, cada foto
  /// lleva T ~/ F y las primeras T % F, uno más (RN-95).
  int? photoNumberOfText(int textIndex) {
    final photoCount = this.photoCount;
    if (photoCount == 0) return null;
    final share = textCount ~/ photoCount;
    final extra = textCount % photoCount;
    final inBigger = extra * (share + 1);
    if (textIndex < inBigger) return textIndex ~/ (share + 1) + 1;
    return extra + (textIndex - inBigger) ~/ share + 1;
  }

  bool get canGenerate =>
      !isSending && entries.isNotEmpty && title.trim().isNotEmpty;

  /// Las fotos elegidas cuyo texto viene con ellas, para el aviso del paso 1.
  List<int> get photosWithTextNumbers => [
    for (final (index, photo) in photos.indexed)
      if (photo.withText) index + 1,
  ];

  MemoryDraft copyWith({
    DraftStep? step,
    List<DraftEntry>? entries,
    String? title,
    bool photoLimitReached = false,
    bool isSending = false,
    String? errorMessage,
  }) => MemoryDraft(
    step: step ?? this.step,
    entries: entries ?? this.entries,
    title: title ?? this.title,
    photoLimitReached: photoLimitReached,
    isSending: isSending,
    errorMessage: errorMessage,
  );
}
