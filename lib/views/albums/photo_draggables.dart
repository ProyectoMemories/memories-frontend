import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

// Los dos arrastres de la cuadrícula del álbum (reorderable_photo_grid.dart):
// anidados, cada uno atiende solo a su tipo de puntero.

const _touchDevices = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.unknown,
};

const _mouseDevices = {PointerDeviceKind.mouse, PointerDeviceKind.trackpad};

/// Mantener apretado y arrastrar: así no se confunde con el scroll.
class TouchPhotoDraggable extends LongPressDraggable<String> {
  const TouchPhotoDraggable({
    super.key,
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
class MousePhotoDraggable extends Draggable<String> {
  const MousePhotoDraggable({
    super.key,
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
