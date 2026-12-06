import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import 'app_buttons.dart';

/// Meses por nombre. La app solo está en español.
const _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// "17 de mayo de 2000".
String longDate(DateTime date) =>
    '${date.day} de ${_months[date.month - 1]} de ${date.year}';

/// Línea bajo la fecha elegida; [warning] la pinta como aviso.
typedef DateNote = ({String text, bool warning});

/// Hoja inferior para elegir la fecha de nacimiento con tres ruedas (design
/// de auth §4). Devuelve la fecha o null si se cancela. [describe] da la línea
/// bajo la fecha, por ejemplo la edad. [firstDate] es un 1 de enero.
Future<DateTime?> showBirthDateSheet(
  BuildContext context, {
  required DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  required DateNote Function(DateTime date) describe,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    // Un solo diseño: en pantallas anchas, del ancho de la columna de auth.
    constraints: const BoxConstraints(maxWidth: AppLayout.narrowWidth),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => BirthDateSheet(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      describe: describe,
    ),
  );
}

class BirthDateSheet extends StatefulWidget {
  const BirthDateSheet({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.describe,
  });

  final DateTime? initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateNote Function(DateTime date) describe;

  /// Claves de las ruedas, para las pruebas.
  static const dayKey = ValueKey('birth-date-day');
  static const monthKey = ValueKey('birth-date-month');
  static const yearKey = ValueKey('birth-date-year');

  @override
  State<BirthDateSheet> createState() => _BirthDateSheetState();
}

class _BirthDateSheetState extends State<BirthDateSheet> {
  late int _year;
  late int _month;
  late int _day;

  /// La fecha no se cambia después (RN-71): solo se confirma una que la
  /// persona eligió, ya sea moviendo una rueda o porque ya la tenía.
  late bool _chosen;

  late final FixedExtentScrollController _days;
  late final FixedExtentScrollController _monthsWheel;
  late final FixedExtentScrollController _years;

  @override
  void initState() {
    super.initState();
    final start = widget.initialDate ?? DateTime(widget.lastDate.year - 18);
    _year = start.year;
    _month = start.month;
    _day = start.day;
    _chosen = widget.initialDate != null;
    _days = FixedExtentScrollController(initialItem: _day - 1);
    _monthsWheel = FixedExtentScrollController(initialItem: _month - 1);
    _years = FixedExtentScrollController(
      initialItem: _year - widget.firstDate.year,
    );
  }

  @override
  void dispose() {
    _days.dispose();
    _monthsWheel.dispose();
    _years.dispose();
    super.dispose();
  }

  DateTime get _date => DateTime(_year, _month, _day);

  /// Último mes que se puede elegir en [year]: no se pasa de hoy.
  int _lastMonth(int year) =>
      year == widget.lastDate.year ? widget.lastDate.month : 12;

  /// Último día que se puede elegir: el del mes y, este mes, el de hoy.
  int _lastDay(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final isCurrentMonth =
        year == widget.lastDate.year && month == widget.lastDate.month;
    return isCurrentMonth ? widget.lastDate.day : daysInMonth;
  }

  /// Aplica un cambio y ajusta mes y día si ya no caben (31 de febrero pasa
  /// a 28 o 29; no se pasa de hoy).
  void _update({int? year, int? month, int? day}) {
    setState(() {
      _chosen = true;
      _year = year ?? _year;
      _month = (month ?? _month).clamp(1, _lastMonth(_year));
      _day = (day ?? _day).clamp(1, _lastDay(_year, _month));
    });
    // Después del cuadro, para no mover una rueda mientras se dibuja. Ojo:
    // onSelectedItemChanged llega con cada valor que pasa en un arrastre, así
    // que el recorte se aplica también a los valores intermedios.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _settle(_monthsWheel, _month - 1);
      _settle(_days, _day - 1);
    });
  }

  void _settle(FixedExtentScrollController wheel, int index) {
    if (wheel.hasClients && wheel.selectedItem != index) {
      wheel.jumpToItem(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final note = widget.describe(_date);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                '¿Cuándo naciste?',
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            _Preview(
              text: _chosen ? longDate(_date) : null,
              note: _chosen ? note : null,
            ),
            const SizedBox(height: 20),
            _Wheels(
              children: [
                _Wheel(
                  key: BirthDateSheet.dayKey,
                  label: 'Día',
                  flex: 2,
                  controller: _days,
                  itemCount: _lastDay(_year, _month),
                  selected: _day - 1,
                  itemLabel: (index) => '${index + 1}',
                  onSelected: (index) => _update(day: index + 1),
                ),
                _Wheel(
                  key: BirthDateSheet.monthKey,
                  label: 'Mes',
                  flex: 4,
                  controller: _monthsWheel,
                  itemCount: _lastMonth(_year),
                  selected: _month - 1,
                  itemLabel: (index) => _months[index],
                  onSelected: (index) => _update(month: index + 1),
                ),
                _Wheel(
                  key: BirthDateSheet.yearKey,
                  label: 'Año',
                  flex: 3,
                  controller: _years,
                  itemCount: widget.lastDate.year - widget.firstDate.year + 1,
                  selected: _year - widget.firstDate.year,
                  itemLabel: (index) => '${widget.firstDate.year + index}',
                  onSelected: (index) =>
                      _update(year: widget.firstDate.year + index),
                ),
              ],
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Usar esta fecha',
              onPressed: _chosen
                  ? () => Navigator.of(context).pop(_date)
                  : null,
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Cancelar',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// La fecha en grande y su nota; antes de elegir, cómo hacerlo.
class _Preview extends StatelessWidget {
  const _Preview({required this.text, required this.note});

  final String? text;
  final DateNote? note;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final text = this.text;
    final note = this.note;
    return ConstrainedBox(
      // Mismo alto con y sin fecha: las ruedas no saltan al elegir.
      constraints: const BoxConstraints(minHeight: 76),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (text == null)
            Text(
              'Mueve las ruedas para elegir tu fecha.',
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            )
          else ...[
            Text(
              text,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (note != null) ...[
              const SizedBox(height: 6),
              // Se anuncia al cambiar: el aviso de menor de 14 no pasa
              // desapercibido para el lector de pantalla.
              Semantics(
                liveRegion: true,
                child: Text(
                  note.text,
                  style: textTheme.labelLarge?.copyWith(
                    fontSize: 14,
                    color: note.warning ? AppColors.danger : AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Alto de cada valor de las ruedas: 44 px para tocarlo.
const _itemExtent = 44.0;
const _wheelHeight = _itemExtent * 5;

/// Las ruedas lado a lado sobre la franja que marca la selección.
class _Wheels extends StatelessWidget {
  const _Wheels({required this.children});

  final List<_Wheel> children;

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
class _Wheel extends StatelessWidget {
  const _Wheel({
    super.key,
    required this.label,
    required this.flex,
    required this.controller,
    required this.itemCount,
    required this.selected,
    required this.itemLabel,
    required this.onSelected,
  });

  final String label;
  final int flex;
  final FixedExtentScrollController controller;
  final int itemCount;
  final int selected;
  final String Function(int index) itemLabel;
  final ValueChanged<int> onSelected;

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
