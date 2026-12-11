import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../view_models/albums/album_notice.dart';
import '../widgets/app_toast.dart';

/// Muestra los avisos de álbumes que son de [place] ("Álbum borrado" en
/// Inicio, "Álbum creado" en el álbum). Los toma al abrirse la pantalla y
/// cuando llegan con ella ya abierta (volver de "Editar álbum").
class AlbumNoticeListener extends ConsumerStatefulWidget {
  const AlbumNoticeListener({
    super.key,
    required this.place,
    required this.child,
  });

  final AlbumNoticePlace place;
  final Widget child;

  @override
  ConsumerState<AlbumNoticeListener> createState() =>
      _AlbumNoticeListenerState();
}

class _AlbumNoticeListenerState extends ConsumerState<AlbumNoticeListener> {
  @override
  void initState() {
    super.initState();
    _showLater();
  }

  /// En el cuadro siguiente: la pantalla ya está y el Scaffold existe.
  void _showLater() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final text = ref.read(albumNoticeProvider.notifier).take(widget.place);
      if (text != null) showAppToast(context, text);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(albumNoticeProvider, (_, next) {
      if (next?.place == widget.place) _showLater();
    });
    return widget.child;
  }
}
