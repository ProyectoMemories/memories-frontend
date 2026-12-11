import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/album.dart';
import '../../view_models/albums/invite_view_model.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_segmented.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/form_error_text.dart';

/// "Invitar al álbum" (V4Invitar, HU-10, design.md §10.3).
class InviteView extends ConsumerStatefulWidget {
  const InviteView({super.key, required this.albumId});

  final String albumId;

  @override
  ConsumerState<InviteView> createState() => _InviteViewState();
}

class _InviteViewState extends ConsumerState<InviteView> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _close() => context.canPop()
      ? context.pop()
      : context.go(AppRoutes.albumMembers(widget.albumId));

  Future<void> _send() async {
    final viewModel = ref.read(
      inviteViewModelProvider(widget.albumId).notifier,
    );
    final sent = await viewModel.send(_email.text);
    if (!mounted) return;
    if (sent) return _close();
    announceIfFieldErrors(
      context,
      ref.read(inviteViewModelProvider(widget.albumId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(inviteViewModelProvider(widget.albumId));
    final enabled = !state.isSending;
    final viewModel = ref.read(
      inviteViewModelProvider(widget.albumId).notifier,
    );
    return AuthFormScaffold(
      barTitle: 'Invitar al álbum',
      isClose: true,
      onBack: _close,
      isBusy: state.isSending,
      errorMessage: state.errorMessage,
      footer: PrimaryButton(
        label: 'Enviar invitación',
        icon: Icons.mail_outline,
        onPressed: _send,
        isLoading: state.isSending,
      ),
      children: [
        AppTextField(
          label: 'Correo de la persona',
          hint: 'correo@ejemplo.com',
          helperText: 'Si no tiene cuenta, tendrá 24 horas para crearla.',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _send(),
          errorText: state.errors[InviteField.email],
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.betweenSections),
        Semantics(
          header: true,
          child: Text(
            'PERMISO',
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
        const SizedBox(height: 8),
        AppSegmented<AlbumRole>(
          values: const [AlbumRole.editor, AlbumRole.viewer],
          selected: state.role,
          labelOf: (role) => role.label,
          subtitleOf: (role) =>
              role == AlbumRole.editor ? 'Sube y genera' : 'Solo ve',
          onSelected: enabled ? viewModel.setRole : null,
        ),
        const SizedBox(height: AppSpacing.betweenSections),
        const _OneUseNote(),
      ],
    );
  }
}

class _OneUseNote extends StatelessWidget {
  const _OneUseNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          const ExcludeSemantics(
            child: Icon(Icons.mail_outline, size: 18, color: AppColors.primary),
          ),
          Expanded(
            child: Text(
              'La invitación es de un solo uso y vence en 24 horas. Si vence, '
              'puedes enviar otra.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
