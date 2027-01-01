import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/albums/album_notice.dart';
import '../../view_models/albums/album_view_model.dart';
import '../albums/album_notice_listener.dart';
import '../app_router.dart';
import '../widgets/app_buttons.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'album_memories_section.dart';
import 'generate_memory_footer.dart';

/// Los recuerdos del álbum en su página (M1c, design.md): el nombre del
/// álbum, "RECUERDOS · N", la cuadrícula y "Generar recuerdo" abajo para
/// dueño y editor (RN-05).
class AlbumMemoriesView extends ConsumerWidget {
  const AlbumMemoriesView({super.key, required this.albumId});

  final String albumId;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.album(albumId));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumProvider(albumId));
    final album = state.value;
    final Widget body;
    if (album != null) {
      body = CenteredScrollArea(
        builder: (context, side, _) => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20 + side, 4, 20 + side, 24),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Text(
                        album.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                  AlbumMemoriesSection(album: album),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (state.isLoading) {
      body = const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Cargando el álbum'),
      );
    } else if (state.hasError) {
      body = MaxWidthBox(
        child: RetryMessage(
          message: 'No pudimos cargar el álbum.',
          onRetry: ref.read(albumProvider(albumId).notifier).reload,
        ),
      );
    } else {
      body = MaxWidthBox(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Este álbum ya no está disponible.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Volver a Inicio',
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
      );
    }
    return AlbumNoticeListener(
      place: AlbumNoticePlace.memories,
      child: Scaffold(
        bottomNavigationBar: album?.canGenerate ?? false
            ? GenerateMemoryFooter(albumId: albumId)
            : null,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MaxWidthBox(
                child: AuthTopBar(
                  title: 'Recuerdos',
                  onBack: () => _back(context),
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
