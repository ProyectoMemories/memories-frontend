import 'package:flutter/material.dart';

import '../../repositories/memories_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../widgets/card_grid.dart';
import 'memory_page_image.dart';
import 'memory_reader_actions.dart';
import 'memory_reader_controls.dart';

/// El recuerdo listo (HU-05, V4RecuerdoLibro y V4RecuerdoCollage): sobre
/// fondo oscuro, un libro página por página o el collage entero.
class MemoryReader extends StatefulWidget {
  const MemoryReader({
    super.key,
    required this.albumId,
    required this.memory,
    required this.onBack,
    required this.onDownload,
    this.isDownloading = false,
    this.onDelete,
  });

  final String albumId;
  final Memory memory;
  final VoidCallback onBack;

  /// Recibe la página que se está viendo (desde 1).
  final void Function(int page) onDownload;
  final bool isDownloading;

  /// Null si no puedo borrarlo (RN-33): no se muestra "Eliminar".
  final VoidCallback? onDelete;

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
    // En PC las flechas van a los lados de la página (P9); en el teléfono,
    // abajo junto al contador, donde llega el pulgar.
    final wide = MediaQuery.sizeOf(context).width >= CardGrid.wideFrom;
    final previous = ReaderPageArrow(
      Icons.chevron_left,
      'Página anterior',
      _current > 0 ? () => _go(_current - 1) : null,
    );
    final next = ReaderPageArrow(
      Icons.chevron_right,
      'Página siguiente',
      _current < _count - 1 ? () => _go(_current + 1) : null,
    );
    final pill = ReaderPagePill(current: _current, count: _count);
    final pages = PageView.builder(
      controller: _pages,
      itemCount: _count,
      onPageChanged: (page) => setState(() => _current = page),
      itemBuilder: (context, index) => MemoryPageImage(
        albumId: widget.albumId,
        memory: widget.memory,
        position: index + 1,
      ),
    );
    return Scaffold(
      backgroundColor: AppColors.viewerBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.wideWidth),
            child: Column(
              children: [
                if (isBook) ReaderPageBars(current: _current, count: _count),
                ReaderTitleBar(memory: widget.memory, onBack: widget.onBack),
                Expanded(
                  child: isBook && wide
                      ? Row(
                          children: [
                            previous,
                            Expanded(child: pages),
                            next,
                          ],
                        )
                      : pages,
                ),
                if (isBook)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: wide
                        ? Center(child: pill)
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [previous, pill, next],
                          ),
                  ),
                ReaderActions(_actions),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<ReaderAction> get _actions => [
    (
      icon: Icons.download_outlined,
      label: 'Descargar',
      onPressed: widget.isDownloading
          ? null
          : () => widget.onDownload(_current + 1),
      isDanger: false,
      isBusy: widget.isDownloading,
    ),
    if (widget.onDelete case final onDelete?)
      (
        icon: Icons.delete_outline,
        label: 'Eliminar',
        onPressed: onDelete,
        isDanger: true,
        isBusy: false,
      ),
  ];
}
