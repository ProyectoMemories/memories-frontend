import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../repositories/memories_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/bottom_actions.dart';
import '../widgets/max_width_box.dart';

/// "Armando tu recuerdo" (HU-04, V4Generando). La barra se mueve sin número:
/// la API no dice por qué página va (P5). Al quedar listo, la pantalla del
/// recuerdo cambia sola.
class GeneratingMemoryView extends StatelessWidget {
  const GeneratingMemoryView({
    super.key,
    required this.memory,
    required this.onBackToAlbum,
  });

  final Memory memory;
  final VoidCallback onBackToAlbum;

  @override
  Widget build(BuildContext context) {
    final what = memory.type == MemoryType.book
        ? 'las fotos y los textos en un libro'
        : 'las fotos en un collage';
    return _StatusLayout(
      art: const _Polaroids(),
      title: 'Armando tu recuerdo',
      message:
          'Estamos uniendo $what. Puedes salir: lo encontrarás en la '
          'pestaña Recuerdos del álbum.',
      extra: SizedBox(
        width: 240,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: const LinearProgressIndicator(
            minHeight: 8,
            semanticsLabel: 'Armando tu recuerdo',
          ),
        ),
      ),
      footer: SecondaryButton(
        label: 'Volver a los recuerdos',
        onPressed: onBackToAlbum,
      ),
    );
  }
}

/// El recuerdo no se pudo armar (HU-04): solo se puede eliminar (RN-58).
class FailedMemoryView extends StatelessWidget {
  const FailedMemoryView({
    super.key,
    required this.onBackToAlbum,
    this.onDelete,
  });

  final VoidCallback onBackToAlbum;

  /// null si no puedo borrarlo (RN-33).
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final onDelete = this.onDelete;
    return _StatusLayout(
      art: const Icon(
        Icons.error_outline,
        size: 56,
        color: AppColors.textSecondary,
      ),
      title: 'No pudimos armar este recuerdo.',
      message: 'Puede que una foto ya no esté en el álbum.',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onDelete != null) ...[
            PrimaryButton(
              label: 'Eliminar recuerdo',
              icon: Icons.delete_outline,
              isDanger: true,
              onPressed: onDelete,
            ),
            const SizedBox(height: 10),
          ],
          SecondaryButton(
            label: 'Volver a los recuerdos',
            onPressed: onBackToAlbum,
          ),
        ],
      ),
    );
  }
}

class _StatusLayout extends StatelessWidget {
  const _StatusLayout({
    required this.art,
    required this.title,
    required this.message,
    required this.footer,
    this.extra,
  });

  final Widget art;
  final String title;
  final String message;
  final Widget footer;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: MaxWidthBox(
                    child: Column(
                      children: [
                        art,
                        const SizedBox(height: 24),
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 290),
                          child: Text(
                            message,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                        if (extra case final extra?) ...[
                          const SizedBox(height: 24),
                          extra,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            BottomActions(child: footer),
          ],
        ),
      ),
    );
  }
}

/// Dos polaroids inclinadas (-8° y 6°) del mockup, solo de adorno.
class _Polaroids extends StatelessWidget {
  const _Polaroids();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        width: 240,
        height: 230,
        child: Stack(
          children: [
            Positioned(
              left: 10,
              top: 20,
              child: _Polaroid(degrees: -8, color: AppColors.coverSand),
            ),
            Positioned(
              left: 70,
              top: 10,
              child: _Polaroid(degrees: 6, color: AppColors.coverWood),
            ),
          ],
        ),
      ),
    );
  }
}

class _Polaroid extends StatelessWidget {
  const _Polaroid({required this.degrees, required this.color});

  final double degrees;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: degrees * math.pi / 180,
      child: Material(
        color: AppColors.surface,
        elevation: 3,
        shadowColor: AppColors.polaroidShadow,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 34),
          child: SizedBox(
            width: 144,
            height: 140,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
