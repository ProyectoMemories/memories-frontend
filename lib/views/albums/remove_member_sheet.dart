import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/members_repository.dart';
import '../../view_models/albums/album_members_view_model.dart';
import '../widgets/app_buttons.dart';
import '../widgets/form_error_text.dart';
import '../widgets/sheet_points.dart';

/// "¿Sacar a … del álbum?" (HU-15, RN-27).
class RemoveMemberSheet extends ConsumerStatefulWidget {
  const RemoveMemberSheet({
    super.key,
    required this.albumId,
    required this.member,
  });

  final String albumId;
  final AlbumMember member;

  @override
  ConsumerState<RemoveMemberSheet> createState() => _RemoveMemberSheetState();
}

class _RemoveMemberSheetState extends ConsumerState<RemoveMemberSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _remove() async {
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await ref
        .read(albumMembersProvider(widget.albumId).notifier)
        .remove(widget.member);
    if (!mounted) return;
    if (error == null) {
      navigator.pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.member.fullName;
    // Mientras espera no se cierra: no se sabría si salió.
    return PopScope(
      canPop: !_busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              '¿Sacar a $name del álbum?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 14),
          const SheetPoints([
            TextSpan(text: 'Perderá el acceso al álbum.'),
            TextSpan(text: 'Lo que subió se queda.'),
          ]),
          FormMessage(_error),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Sacar del álbum',
            icon: Icons.person_remove_outlined,
            onPressed: _remove,
            isLoading: _busy,
            isDanger: true,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Cancelar',
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
