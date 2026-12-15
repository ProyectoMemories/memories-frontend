import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../repositories/albums_repository.dart';
import '../theme/app_colors.dart';
import 'album_dates_text.dart';

/// Color de la categoría donde irá la portada (llega con A4, design.md §4).
Color albumCoverColor(AlbumCategory category) => switch (category.base) {
  AlbumBaseCategory.travel || null => AppColors.coverWood,
  AlbumBaseCategory.family ||
  AlbumBaseCategory.personal => AppColors.coverEarth,
  AlbumBaseCategory.friends => AppColors.coverSand,
  AlbumBaseCategory.celebrations ||
  AlbumBaseCategory.partner => AppColors.coverRose,
  AlbumBaseCategory.studies => AppColors.coverOlive,
  AlbumBaseCategory.work => AppColors.coverMoss,
};

/// Tarjeta tipo polaroid de un álbum en Inicio (HU-01, mockup "Inicio").
class AlbumCard extends StatelessWidget {
  const AlbumCard({
    super.key,
    required this.album,
    required this.index,
    required this.onTap,
    this.coverHeight = 104,
  });

  final Album album;

  /// Posición en la cuadrícula: decide el giro, como en el mockup.
  final int index;
  final VoidCallback onTap;

  /// 104 px en el teléfono y 150 px en PC (W4Inicio).
  final double coverHeight;

  static const _degrees = [-2.0, 1.5, 1.0, -1.5];

  /// Bajo el nombre: la fecha en los míos; en los compartidos, de quién es
  /// y mi rol ("De Ana Ríos · Editor", P4 de A3b).
  String? get _detail {
    final dates = album.dates;
    if (!album.isOwner) return _sharedDetail;
    return dates == null ? null : albumDatesText(dates);
  }

  String get _sharedDetail => switch (album.owner) {
    final owner? => 'De ${owner.fullName} · ${album.role.label}',
    null => album.role.label,
  };

  String get _spoken => [
    album.name,
    album.category.label,
    if (!album.isOwner) _sharedDetail.replaceFirst(' · ', ', '),
    if (album.dates case final dates?) albumDatesSpoken(dates),
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final detail = _detail;
    return Semantics(
      container: true,
      button: true,
      label: _spoken,
      excludeSemantics: true,
      onTap: onTap,
      child: Transform.rotate(
        angle: _degrees[index % _degrees.length] * math.pi / 180,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(4),
          shadowColor: AppColors.polaroidShadow,
          elevation: 3,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Cover(
                    color: albumCoverColor(album.category),
                    label: album.category.label,
                    height: coverHeight,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 8, 2, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          album.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            height: 1.2,
                          ),
                        ),
                        if (detail != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({
    required this.color,
    required this.label,
    required this.height,
  });

  final Color color;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(8),
      alignment: Alignment.bottomLeft,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.onPrimary,
        ),
      ),
    );
  }
}
