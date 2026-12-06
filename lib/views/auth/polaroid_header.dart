import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Las tres polaroids de la cabecera del mockup. Es decoración: el lector de
/// pantalla la salta.
class PolaroidHeader extends StatelessWidget {
  const PolaroidHeader({super.key});

  @override
  Widget build(BuildContext context) {
    // Posiciones del mockup (390 px de ancho), recortadas a lo que ocupan
    // las fotos. Se achica en pantallas angostas.
    return ExcludeSemantics(
      child: SizedBox(
        height: 250,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 330,
            height: 250,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _Polaroid(
                  left: 0,
                  top: 30,
                  photo: const Size(134, 130),
                  degrees: -7,
                  color: AppColors.polaroidPhotos[0],
                ),
                _Polaroid(
                  left: 166,
                  top: 14,
                  photo: const Size(134, 130),
                  degrees: 5,
                  color: AppColors.polaroidPhotos[1],
                ),
                _Polaroid(
                  left: 84,
                  top: 66,
                  photo: const Size(144, 140),
                  degrees: -1,
                  color: AppColors.polaroidPhotos[2],
                  caption: 'marzo, 2026',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Polaroid extends StatelessWidget {
  const _Polaroid({
    required this.left,
    required this.top,
    required this.photo,
    required this.degrees,
    required this.color,
    this.caption,
  });

  final double left;
  final double top;
  final Size photo;
  final double degrees;
  final Color color;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Positioned(
      left: left,
      top: top,
      child: Transform.rotate(
        angle: degrees * math.pi / 180,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(4),
            boxShadow: const [
              BoxShadow(
                color: AppColors.polaroidShadow,
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: photo.width,
                height: photo.height,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(
                height: caption == null ? 28 : 32,
                child: caption == null
                    ? null
                    : Center(
                        child: Text(
                          caption!,
                          style: textTheme.bodyMedium?.copyWith(
                            fontFamily: AppFonts.titles,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: AppColors.label,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
