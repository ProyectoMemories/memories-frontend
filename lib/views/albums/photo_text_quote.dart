import 'package:flutter/material.dart';

import '../../repositories/descriptions_repository.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'text_author.dart';

/// El texto de una foto en "Foto" (HU-42, V4Foto, design.md §18.1): entre
/// comillas, con el borde dorado a la izquierda, y quién lo escribió.
class PhotoTextQuote extends StatelessWidget {
  const PhotoTextQuote({super.key, required this.text, required this.me});

  final Description text;

  /// Mi @usuario, para "Escrito por ti".
  final String? me;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 14),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(quoted(text.text), style: quoteStyle(17)),
          const SizedBox(height: 4),
          Text(
            textAuthor(text, me),
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
