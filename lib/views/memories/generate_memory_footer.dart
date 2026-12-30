import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_router.dart';
import '../widgets/app_buttons.dart';
import '../widgets/bottom_actions.dart';

/// "Generar recuerdo" fijo abajo en la página de recuerdos, solo para dueño y
/// editor (P2, RN-05).
class GenerateMemoryFooter extends StatelessWidget {
  const GenerateMemoryFooter({super.key, required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context) {
    return BottomActions(
      child: PrimaryButton(
        label: 'Generar recuerdo',
        icon: Icons.auto_stories_outlined,
        onPressed: () => context.push(AppRoutes.newMemory(albumId)),
      ),
    );
  }
}
