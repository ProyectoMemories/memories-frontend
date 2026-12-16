import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Tarjeta del lector en el álbum (HU-18, V4AlbumLector): explica por qué
/// no ve "Subir fotos".
class ViewerNoticeCard extends StatelessWidget {
  const ViewerNoticeCard({super.key});

  static const text =
      'Como lector puedes ver el álbum y sus fotos. No puedes subir ni '
      'borrar.';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: Icon(
              Icons.visibility_outlined,
              size: 18,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
