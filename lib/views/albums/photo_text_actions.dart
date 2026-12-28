import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/album.dart';
import '../../repositories/photo.dart';
import '../../view_models/albums/photo_rules.dart';
import '../app_router.dart';
import '../widgets/app_buttons.dart';
import 'delete_text_sheet.dart';

/// "Escribir un texto" si no tiene y puedo (RN-91); si tiene, "Corregir
/// texto" (o "Reemplazar texto" si es de otra persona y soy el dueño) y
/// "Borrar texto", según lo que diga la API.
List<Widget> photoTextButtons(
  BuildContext context,
  Album album,
  Photo photo,
  String? me,
) {
  void write() => context.push(AppRoutes.photoText(album.id, photo.id));
  final text = photo.description;
  if (text == null) {
    return [
      if (canWritePhotoText(album, photo, me))
        SecondaryButton(
          label: 'Escribir un texto',
          icon: Icons.notes,
          onPressed: write,
        ),
    ];
  }
  final mine = me != null && text.writtenBy?.username == me;
  return [
    if (text.canChange)
      SecondaryButton(
        label: mine ? 'Corregir texto' : 'Reemplazar texto',
        icon: Icons.edit_note,
        onPressed: write,
      ),
    if (text.canDelete)
      SecondaryButton(
        label: 'Borrar texto',
        icon: Icons.delete_outline,
        isDanger: true,
        onPressed: () => showDeleteTextSheet(
          context,
          albumId: album.id,
          text: text,
          photo: photo,
        ),
      ),
  ];
}
