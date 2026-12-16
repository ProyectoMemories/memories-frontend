import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../app_router.dart';
import '../widgets/app_sheet.dart';
import '../widgets/option_row.dart';
import 'album_cover_sheet.dart';
import 'delete_album_sheet.dart';

/// "Opciones del álbum" del dueño (HU-04, HU-10, HU-20): editar, portada,
/// miembros y borrar.
Future<void> showAlbumOptionsSheet(BuildContext context, Album album) async {
  final choice = await showAppSheet<_Option>(
    context,
    builder: (sheet) => _AlbumOptions(album),
  );
  if (!context.mounted) return;
  switch (choice) {
    case _Option.edit:
      await context.push(AppRoutes.editAlbum(album.id));
    case _Option.cover:
      await showAlbumCoverSheet(context, album.id);
    case _Option.members:
      await context.push(AppRoutes.albumMembers(album.id));
    case _Option.delete:
      await showDeleteAlbumSheet(context, album);
    case null:
      break;
  }
}

enum _Option { edit, cover, members, delete }

class _AlbumOptions extends StatelessWidget {
  const _AlbumOptions(this.album);

  final Album album;

  @override
  Widget build(BuildContext context) {
    void choose(_Option option) => Navigator.of(context).pop(option);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            album.name,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        OptionRow(
          icon: Icons.edit_outlined,
          label: 'Editar álbum',
          subtitle: 'Nombre, categoría, fecha y descripción',
          onTap: () => choose(_Option.edit),
        ),
        const Divider(height: 1, indent: 52),
        OptionRow(
          icon: Icons.image_outlined,
          label: 'Portada',
          subtitle: 'Elegir, subir o quitar',
          onTap: () => choose(_Option.cover),
        ),
        const Divider(height: 1, indent: 52),
        OptionRow(
          icon: Icons.group_outlined,
          label: 'Miembros',
          subtitle: 'Invitar, cambiar rol o sacar',
          onTap: () => choose(_Option.members),
        ),
        const Divider(height: 1, indent: 52),
        OptionRow(
          icon: Icons.delete_outline,
          label: 'Borrar álbum',
          subtitle: 'Se borra todo su contenido',
          isDanger: true,
          onTap: () => choose(_Option.delete),
        ),
      ],
    );
  }
}
