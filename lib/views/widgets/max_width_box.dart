import 'package:flutter/widgets.dart';

import '../theme/app_layout.dart';

/// Un solo diseño para teléfono y PC (CLAUDE.md §7): en pantallas anchas, el
/// contenido no pasa de [maxWidth] y queda alineado según [alignment].
class MaxWidthBox extends StatelessWidget {
  const MaxWidthBox({
    super.key,
    this.maxWidth = AppLayout.narrowWidth,
    this.alignment = Alignment.center,
    required this.child,
  });

  final double maxWidth;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
