import 'package:flutter/material.dart';

import '../auth/polaroid_header.dart';
import '../theme/app_colors.dart';
import '../widgets/form_error_text.dart';
import '../widgets/max_width_box.dart';
import '../widgets/system_back.dart';

/// La página de "Aceptar invitación" (V4AceptarInvitacion): chip, dos
/// polaroids, título, detalles y botones abajo. Sin barra, como el mockup.
class InvitationCard extends StatelessWidget {
  const InvitationCard({
    super.key,
    required this.onBack,
    required this.title,
    this.albumName,
    required this.details,
    this.errorMessage,
    required this.actions,
  });

  final VoidCallback onBack;
  final String title;

  /// Sin sesión no se sabe: la polaroid va sin nombre.
  final String? albumName;
  final List<Widget> details;
  final String? errorMessage;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final error = errorMessage;
    return SystemBack(
      onBack: onBack,
      child: Scaffold(
        body: SafeArea(
          // Ocupa todo el ancho para que en PC la barra vaya al borde; el
          // margen va en el padding (un Align aquí rompería el Spacer).
          child: CenteredScrollArea(
            builder: (context, side, _) => CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24 + side, 40, 24 + side, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: _OpenedChip()),
                        const SizedBox(height: 20),
                        Semantics(
                          label: albumName == null ? null : 'Álbum $albumName',
                          child: _Photos(albumName: albumName),
                        ),
                        const SizedBox(height: 20),
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: textTheme.headlineSmall?.copyWith(
                              fontSize: 26,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        DefaultTextStyle.merge(
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(fontSize: 15),
                          child: Column(spacing: 8, children: details),
                        ),
                        const Spacer(),
                        if (error != null) ...[
                          const SizedBox(height: 16),
                          FormErrorText(error),
                        ],
                        const SizedBox(height: 16),
                        ...[
                          for (final action in actions) ...[
                            action,
                            const SizedBox(height: 10),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OpenedChip extends StatelessWidget {
  const _OpenedChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 38),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: const ShapeDecoration(
        color: AppColors.iconTile,
        shape: StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          const Icon(Icons.mail_outline, size: 18, color: AppColors.chipText),
          Text(
            'Abriste una invitación',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.chipText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dos polaroids, −6° y 3°; la de adelante con el nombre del álbum (P4: sin
/// categoría, con el color de "personalizada").
class _Photos extends StatelessWidget {
  const _Photos({required this.albumName});

  final String? albumName;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: 240,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 300,
            height: 240,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const PolaroidPhoto(
                  left: 30,
                  top: 10,
                  photo: Size(154, 150),
                  degrees: -6,
                  color: AppColors.coverSand,
                ),
                PolaroidPhoto(
                  left: 80,
                  top: 30,
                  photo: const Size(164, 150),
                  degrees: 3,
                  color: AppColors.coverWood,
                  caption: albumName,
                  captionStyle: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(
                        fontFamily: AppFonts.titles,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
