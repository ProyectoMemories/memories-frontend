import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../../repositories/photo.dart';
import '../theme/app_colors.dart';
import 'photo_date_text.dart';
import 'photo_grid.dart';

/// La cuadrícula del álbum para el dueño y los editores (HU-30, D104,
/// design.md §16.3), sin paquetes: cada miniatura se arrastra y es a la vez
/// el lugar donde se suelta otra. Las demás se corren mientras se arrastra.
///
/// - Teléfono: mantener apretada y arrastrar.
/// - PC: arrastrar con el mouse. Un clic sin mover abre la foto.
/// - Lector de pantalla: "Mover antes" y "Mover después".
/// - Teclado: con la foto enfocada, Ctrl + ← y Ctrl + →.
class SliverReorderablePhotoGrid extends StatefulWidget {
  const SliverReorderablePhotoGrid({
    super.key,
    required this.albumId,
    required this.photos,
    required this.placeholder,
    required this.hasMore,
    required this.onMove,
    required this.onTap,
    this.enabled = true,
  });

  final String albumId;
  final List<Photo> photos;
  final Color placeholder;

  /// Si faltan páginas, el total no se sabe: no se dice "4 de 30".
  final bool hasMore;

  /// Lleva la foto de `from` a `to`; quien la usa cambia [photos].
  final void Function(int from, int to) onMove;

  /// Tocar una foto la abre.
  final void Function(Photo photo) onTap;

  /// false mientras se guarda.
  final bool enabled;

  @override
  State<SliverReorderablePhotoGrid> createState() =>
      _SliverReorderablePhotoGridState();
}

class _SliverReorderablePhotoGridState
    extends State<SliverReorderablePhotoGrid> {
  EdgeDraggingAutoScroller? _autoScroller;

  int _indexOf(String photoId) =>
      widget.photos.indexWhere((photo) => photo.id == photoId);

  /// Al pasar sobre otra foto, la arrastrada toma su lugar.
  bool _hover(String draggedId, int to) {
    final from = _indexOf(draggedId);
    if (from >= 0 && from != to) widget.onMove(from, to);
    return from >= 0;
  }

  /// Con el teclado o el lector: mueve y dice dónde quedó.
  void _step(int index, int delta) {
    final to = index + delta;
    if (!widget.enabled || to < 0 || to >= widget.photos.length) return;
    widget.onMove(index, to);
    SemanticsService.sendAnnouncement(
      View.of(context),
      'Ahora es la ${_place(to)}',
      Directionality.of(context),
    );
  }

  // La lista baja o sube sola si la foto se arrastra cerca del borde. Uno
  // nuevo en cada arrastre: el Scrollable pudo cambiar.
  void _startDrag() => _autoScroller = null;

  void _scrollNear(Offset pointer) {
    final scroller = _autoScroller ??= EdgeDraggingAutoScroller(
      Scrollable.of(context),
      velocityScalar: 20,
    );
    scroller.startAutoScrollIfNecessary(
      Rect.fromCenter(center: pointer, width: 60, height: 60),
    );
  }

  void _stopScroll() => _autoScroller?.stopAutoScroll();

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverGrid.builder(
        gridDelegate: photoGridDelegate(constraints.crossAxisExtent),
        itemCount: photos.length,
        // Con la clave, cada miniatura (y su foco) sigue a su foto.
        findChildIndexCallback: (key) =>
            key is ValueKey<String> ? _nonNegative(_indexOf(key.value)) : null,
        itemBuilder: (context, index) {
          final photo = photos[index];
          return _ArrangeTile(
            key: ValueKey(photo.id),
            albumId: widget.albumId,
            photo: photo,
            placeholder: widget.placeholder,
            position: widget.hasMore ? null : _place(index),
            enabled: widget.enabled,
            onTap: () => widget.onTap(photo),
            onHover: (draggedId) => _hover(draggedId, index),
            onMoveBefore: index > 0 ? () => _step(index, -1) : null,
            onMoveAfter: index < photos.length - 1
                ? () => _step(index, 1)
                : null,
            onDragStarted: _startDrag,
            onDragUpdate: _scrollNear,
            onDragEnd: _stopScroll,
          );
        },
      ),
    );
  }

  String _place(int index) => widget.hasMore
      ? '${index + 1}'
      : '${index + 1} de ${widget.photos.length}';

  static int? _nonNegative(int index) => index < 0 ? null : index;
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.delta);

  final int delta;
}

class _ArrangeTile extends StatefulWidget {
  const _ArrangeTile({
    super.key,
    required this.albumId,
    required this.photo,
    required this.placeholder,
    required this.position,
    required this.enabled,
    required this.onTap,
    required this.onHover,
    required this.onMoveBefore,
    required this.onMoveAfter,
    required this.onDragStarted,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final String albumId;
  final Photo photo;
  final Color placeholder;
  final String? position;
  final bool enabled;
  final VoidCallback onTap;
  final bool Function(String draggedId) onHover;

  /// null en el borde.
  final VoidCallback? onMoveBefore;
  final VoidCallback? onMoveAfter;
  final VoidCallback onDragStarted;
  final void Function(Offset pointer) onDragUpdate;
  final VoidCallback onDragEnd;

  @override
  State<_ArrangeTile> createState() => _ArrangeTileState();
}

class _ArrangeTileState extends State<_ArrangeTile> {
  bool _focused = false;

  static const _shortcuts = {
    SingleActivator(LogicalKeyboardKey.arrowLeft, control: true): _MoveIntent(
      -1,
    ),
    SingleActivator(LogicalKeyboardKey.arrowRight, control: true): _MoveIntent(
      1,
    ),
  };

  void _move(_MoveIntent intent) =>
      (intent.delta < 0 ? widget.onMoveBefore : widget.onMoveAfter)?.call();

  @override
  Widget build(BuildContext context) {
    final thumbnail = PhotoThumbnail(
      albumId: widget.albumId,
      photo: widget.photo,
      placeholder: widget.placeholder,
      overlay: Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: widget.onTap),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final draggable = _draggable(thumbnail, constraints.biggest);
        return FocusableActionDetector(
          enabled: widget.enabled,
          shortcuts: _shortcuts,
          actions: {_MoveIntent: CallbackAction<_MoveIntent>(onInvoke: _move)},
          onShowFocusHighlight: (focused) => setState(() => _focused = focused),
          child: Semantics(
            label: [
              photoSpokenLabel(widget.photo.takenOn),
              if (widget.photo.location != null) 'con lugar guardado',
              ?widget.position,
            ].join(', '),
            excludeSemantics: true,
            button: true,
            onTap: widget.onTap,
            onTapHint: 'Abrir',
            customSemanticsActions: {
              if (widget.enabled && widget.onMoveBefore != null)
                const CustomSemanticsAction(label: 'Mover antes'):
                    widget.onMoveBefore!,
              if (widget.enabled && widget.onMoveAfter != null)
                const CustomSemanticsAction(label: 'Mover después'):
                    widget.onMoveAfter!,
            },
            child: DragTarget<String>(
              onWillAcceptWithDetails: (details) =>
                  widget.enabled && widget.onHover(details.data),
              builder: (context, _, _) => DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: _focused
                      ? Border.all(color: AppColors.primary, width: 3)
                      : null,
                ),
                child: draggable,
              ),
            ),
          ),
        );
      },
    );
  }

  /// El dedo y el mouse arrastran cada uno con su gesto: anidados, cada uno
  /// atiende solo a su tipo de puntero.
  Widget _draggable(Widget thumbnail, Size size) {
    if (!widget.enabled) return thumbnail;
    final feedback = SizedBox.fromSize(
      size: size,
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(6),
        child: thumbnail,
      ),
    );
    final dragging = Opacity(opacity: 0.3, child: thumbnail);
    void update(DragUpdateDetails details) =>
        widget.onDragUpdate(details.globalPosition);
    void end() => widget.onDragEnd();
    return _TouchDraggable(
      data: widget.photo.id,
      feedback: feedback,
      childWhenDragging: dragging,
      onDragStarted: widget.onDragStarted,
      onDragUpdate: update,
      onDragEnd: (_) => end(),
      onDragCompleted: end,
      onDraggableCanceled: (_, _) => end(),
      child: _MouseDraggable(
        data: widget.photo.id,
        feedback: feedback,
        childWhenDragging: dragging,
        onDragStarted: widget.onDragStarted,
        onDragUpdate: update,
        onDragEnd: (_) => end(),
        onDragCompleted: end,
        onDraggableCanceled: (_, _) => end(),
        child: MouseRegion(cursor: SystemMouseCursors.grab, child: thumbnail),
      ),
    );
  }
}

const _touchDevices = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.unknown,
};

const _mouseDevices = {PointerDeviceKind.mouse, PointerDeviceKind.trackpad};

/// Mantener apretado y arrastrar: así no se confunde con el scroll.
class _TouchDraggable extends LongPressDraggable<String> {
  const _TouchDraggable({
    required super.child,
    required super.feedback,
    super.data,
    super.childWhenDragging,
    super.onDragStarted,
    super.onDragUpdate,
    super.onDragEnd,
    super.onDragCompleted,
    super.onDraggableCanceled,
  });

  @override
  DelayedMultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) =>
      DelayedMultiDragGestureRecognizer(
          delay: delay,
          supportedDevices: _touchDevices,
        )
        ..onStart = (position) {
          final drag = onStart(position);
          if (drag != null) HapticFeedback.selectionClick();
          return drag;
        };
}

/// Con el mouse se arrastra al momento, como en cualquier programa de PC.
class _MouseDraggable extends Draggable<String> {
  const _MouseDraggable({
    required super.child,
    required super.feedback,
    super.data,
    super.childWhenDragging,
    super.onDragStarted,
    super.onDragUpdate,
    super.onDragEnd,
    super.onDragCompleted,
    super.onDraggableCanceled,
  });

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) =>
      ImmediateMultiDragGestureRecognizer(supportedDevices: _mouseDevices)
        ..onStart = onStart;
}
