import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Alto de cada valor de las ruedas: 44 px para tocarlo.
const _itemExtent = 44.0;
const _wheelHeight = _itemExtent * 5;

/// Las ruedas lado a lado sobre la franja que marca la selección.
class DateWheels extends StatelessWidget {
  const DateWheels({super.key, required this.children});

  final List<DateWheel> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (final wheel in children)
              Expanded(
                flex: wheel.flex,
                child: ExcludeSemantics(
                  child: Text(
                    wheel.label.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: _wheelHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Franja de la selección, como el cuadro del ícono del mockup.
              Container(
                height: _itemExtent,
                decoration: BoxDecoration(
                  color: AppColors.iconTile,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              // En web también se arrastra con el mouse: el comportamiento por
              // defecto solo deja arrastrar con toque, lápiz y trackpad.
              ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                child: Row(
                  children: [
                    for (final wheel in children)
                      Expanded(flex: wheel.flex, child: wheel),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Una rueda: se mueve arrastrando (también con el mouse), con la rueda del
/// mouse, tocando un valor o, con foco, con las flechas arriba y abajo. Para
/// el lector de pantalla es un control ajustable ("Día, 17").
class DateWheel extends StatelessWidget {
  const DateWheel({
    super.key,
    required this.label,
    required this.flex,
    required this.controller,
    required this.itemCount,
    required this.selected,
    required this.itemLabel,
    required this.onSelected,
    this.enabled = true,
  });

  final String label;
  final int flex;
  final FixedExtentScrollController controller;
  final int itemCount;
  final int selected;
  final String Function(int index) itemLabel;
  final ValueChanged<int> onSelected;

  /// Apagada no se mueve ni toma el foco, y el lector la anuncia como no
  /// disponible (el día de una foto con "Sin mes").
  final bool enabled;

  void _moveTo(int index) {
    // Tocar el valor que ya está al centro no mueve la rueda ni avisa:
    // también cuenta como elegido (RN-71 pide una elección explícita).
    if (index == selected) {
      onSelected(index);
      return;
    }
    controller.animateToItem(
      index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => -1,
      LogicalKeyboardKey.arrowDown => 1,
      _ => 0,
    };
    final next = selected + step;
    if (step == 0 || next < 0 || next >= itemCount) {
      return KeyEventResult.ignored;
    }
    _moveTo(next);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    if (!enabled) return _disabledWheel(Theme.of(context).textTheme);
    final textTheme = Theme.of(context).textTheme;
    final hasNext = selected + 1 < itemCount;
    final hasPrevious = selected > 0;
    return Focus(
      onKeyEvent: _onKey,
      child: Builder(
        builder: (context) => DecoratedBox(
          // Borde visible con foco de teclado (WCAG 2.4.7).
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Focus.of(context).hasFocus
                  ? AppColors.primary
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: _semanticWheel(textTheme, hasNext, hasPrevious),
        ),
      ),
    );
  }

  Widget _disabledWheel(TextTheme textTheme) {
    return Semantics(
      label: label,
      value: 'no disponible',
      enabled: false,
      child: ExcludeSemantics(
        child: Center(
          child: Text(
            itemLabel(selected),
            style: textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _semanticWheel(TextTheme textTheme, bool hasNext, bool hasPrevious) {
    return Semantics(
      label: label,
      value: itemLabel(selected),
      increasedValue: hasNext ? itemLabel(selected + 1) : null,
      decreasedValue: hasPrevious ? itemLabel(selected - 1) : null,
      onIncrease: hasNext ? () => _moveTo(selected + 1) : null,
      onDecrease: hasPrevious ? () => _moveTo(selected - 1) : null,
      child: ExcludeSemantics(
        child: ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: _itemExtent,
          physics: const FixedExtentScrollPhysics(),
          diameterRatio: 1.8,
          overAndUnderCenterOpacity: 0.45,
          onSelectedItemChanged: onSelected,
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: itemCount,
            builder: (context, index) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _moveTo(index),
              child: Center(
                child: Text(
                  itemLabel(index),
                  style: index == selected
                      ? textTheme.bodyLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        )
                      : textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
