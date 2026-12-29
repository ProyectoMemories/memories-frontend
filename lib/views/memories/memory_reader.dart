import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/memories_repository.dart';
import '../../view_models/memories/memory_images.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import 'memory_texts.dart';

/// Una acción de abajo del visor ("Descargar", "Eliminar").
typedef ReaderAction = ({
  IconData icon,
  String label,
  VoidCallback? onPressed,
  bool isDanger,
});

/// El recuerdo listo (HU-05, V4RecuerdoLibro y V4RecuerdoCollage): sobre
/// fondo oscuro, un libro página por página o el collage entero.
class MemoryReader extends StatefulWidget {
  const MemoryReader({
    super.key,
    required this.albumId,
    required this.memory,
    required this.onBack,
    this.actions = const [],
  });

  final String albumId;
  final Memory memory;
  final VoidCallback onBack;
  final List<ReaderAction> actions;

  @override
  State<MemoryReader> createState() => _MemoryReaderState();
}

class _MemoryReaderState extends State<MemoryReader> {
  final _pages = PageController();
  int _current = 0;

  int get _count => widget.memory.pageCount;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final isBook = widget.memory.type == MemoryType.book && _count > 1;
    return Scaffold(
      backgroundColor: AppColors.viewerBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.wideWidth),
            child: Column(
              children: [
                if (isBook) _PageBars(current: _current, count: _count),
                _Bar(memory: widget.memory, onBack: widget.onBack),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _count,
                    onPageChanged: (page) => setState(() => _current = page),
                    itemBuilder: (context, index) => _Page(
                      albumId: widget.albumId,
                      memory: widget.memory,
                      position: index + 1,
                    ),
                  ),
                ),
                if (isBook)
                  _PageControls(
                    current: _current,
                    count: _count,
                    onPrevious: _current > 0 ? () => _go(_current - 1) : null,
                    onNext: _current < _count - 1
                        ? () => _go(_current + 1)
                        : null,
                  ),
                _Actions(widget.actions),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Una barra por página: las vistas claras y las demás oscuras.
class _PageBars extends StatelessWidget {
  const _PageBars({required this.current, required this.count});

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

class _Bar extends ConsumerWidget {
  const _Bar({required this.memory, required this.onBack});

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

/// Una página entera (4:5), ajustada al espacio que hay.
class _Page extends ConsumerStatefulWidget {
  const _Page({
    required this.albumId,
    required this.memory,
    required this.position,
  });

  final String albumId;
  final Memory memory;
  final int position;

  @override
  ConsumerState<_Page> createState() => _PageState();
}

class _PageState extends ConsumerState<_Page> {
  /// Sube con "Reintentar": la imagen fallida no queda en el imageCache.
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final image = ref
        .watch(memoryImagesProvider)
        .page(widget.albumId, widget.memory.id, widget.position);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x59000000),
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image(
                  key: ValueKey(_attempt),
                  // Se decodifica al ancho que se ve, no a 1440 px (§10).
                  image: ResizeImage.resizeIfNeeded(
                    (constraints.maxWidth * dpr).round(),
                    null,
                    image,
                  ),
                  fit: BoxFit.cover,
                  semanticLabel:
                      'Página ${widget.position} de ${widget.memory.pageCount}',
                  frameBuilder: (context, child, frame, sync) =>
                      frame == null && !sync
                      ? const Center(
                          child: CircularProgressIndicator(
                            semanticsLabel: 'Cargando la página',
                          ),
                        )
                      : child,
                  errorBuilder: (context, _, _) =>
                      _PageError(onRetry: () => setState(() => _attempt++)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageError extends StatelessWidget {
  const _PageError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'No pudimos cargar esta página.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}

/// Flechas y "Página 3 de 4" (P6: sin "A mi ritmo").
class _PageControls extends StatelessWidget {
  const _PageControls({
    required this.current,
    required this.count,
    required this.onPrevious,
    required this.onNext,
  });

  final int current;
  final int count;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    Widget arrow(IconData icon, String tooltip, VoidCallback? onPressed) =>
        IconButton(
          tooltip: tooltip,
          constraints: const BoxConstraints.tightFor(width: 46, height: 46),
          icon: Icon(icon),
          color: AppColors.viewerText,
          disabledColor: AppColors.viewerTrack,
          onPressed: onPressed,
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          arrow(Icons.chevron_left, 'Página anterior', onPrevious),
          Semantics(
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
          ),
          arrow(Icons.chevron_right, 'Página siguiente', onNext),
        ],
      ),
    );
  }
}

/// Botones de 58 px sobre fondo oscuro. Con uno solo, no se estira (§3).
class _Actions extends StatelessWidget {
  const _Actions(this.actions);

  final List<ReaderAction> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox(height: 24);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (index, action) in actions.indexed) ...[
            if (index > 0) const SizedBox(width: 8),
            Expanded(child: _ActionButton(action)),
          ],
          if (actions.length == 1) const Spacer(),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton(this.action);

  final ReaderAction action;

  @override
  Widget build(BuildContext context) {
    final color = action.isDanger
        ? AppColors.viewerDanger
        : AppColors.viewerText;
    return Material(
      color: AppColors.viewerSurface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action.onPressed,
        child: SizedBox(
          height: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(action.icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(
                action.label,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontWeight: FontWeight.w800, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
