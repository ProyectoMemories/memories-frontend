import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/memories_repository.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../theme/app_colors.dart';
import 'memory_texts.dart';

// Barras, título, flechas y contador del visor (design.md §3).

/// Una barra por página: las vistas claras y las demás oscuras.
class ReaderPageBars extends StatelessWidget {
  const ReaderPageBars({super.key, required this.current, required this.count});

  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(
          children: [
            for (var page = 0; page < count; page++) ...[
              if (page > 0) const SizedBox(width: 4),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: page <= current
                        ? AppColors.viewerText
                        : AppColors.viewerTrack,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ReaderTitleBar extends ConsumerWidget {
  const ReaderTitleBar({super.key, required this.memory, required this.onBack});

  final Memory memory;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(myProfileProvider).value?.username;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Volver',
            constraints: const BoxConstraints.tightFor(width: 46, height: 46),
            icon: const Icon(Icons.chevron_left, color: AppColors.viewerText),
            onPressed: onBack,
          ),
          Expanded(
            child: Column(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    memory.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      color: AppColors.viewerText,
                    ),
                  ),
                ),
                Text(
                  memoryGeneratedText(memory, me),
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.viewerMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 46),
        ],
      ),
    );
  }
}

class ReaderPageArrow extends StatelessWidget {
  const ReaderPageArrow(this.icon, this.tooltip, this.onPressed, {super.key});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    constraints: const BoxConstraints.tightFor(width: 46, height: 46),
    icon: Icon(icon),
    color: AppColors.viewerText,
    disabledColor: AppColors.viewerTrack,
    onPressed: onPressed,
  );
}

/// "Página 3 de 4" (P6: sin "A mi ritmo").
class ReaderPagePill extends StatelessWidget {
  const ReaderPagePill({super.key, required this.current, required this.count});

  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.viewerSurface,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          'Página ${current + 1} de $count',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.viewerText,
          ),
        ),
      ),
    );
  }
}
