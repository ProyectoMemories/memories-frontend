import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/memories_repository.dart';
import '../auth/session_notifier.dart';
import '../form_status.dart';
import 'album_memories_view_model.dart';

/// Cada cuánto pregunta "Armando tu recuerdo" (P1 del backend).
const generatingMemoryPollInterval = Duration(seconds: 2);

typedef MemoryArgs = ({String albumId, String memoryId});

/// El recuerdo abierto (HU-04, HU-05, design.md §6). `null` es "no
/// disponible": no existe o ya no tengo acceso (404, D60). Un fallo de
/// conexión queda como `AsyncError` y se reintenta con [reload].
class MemoryViewModel extends AsyncNotifier<Memory?> {
  MemoryViewModel(this._args);

  final MemoryArgs _args;
  Timer? _timer;

  /// Con la red lenta, una vuelta no empieza antes de que termine la otra.
  bool _polling = false;

  @override
  Future<Memory?> build() async {
    ref.onDispose(_stop);
    // Al cambiar de cuenta se vuelve a pedir (RNF-02).
    if (ref.watch(sessionProvider) != SessionStatus.signedIn) return null;
    final memory = await _fetch();
    _watch(memory);
    return memory;
  }

  void reload() {
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<Memory?> _fetch() async {
    try {
      return await ref
          .read(memoriesRepositoryProvider)
          .get(_args.albumId, _args.memoryId);
    } on ApiError catch (error) {
      if (error.code == ApiErrorCode.notFound) return null;
      rethrow;
    }
  }

  /// Pregunta mientras se genera y para al quedar listo o fallar.
  void _watch(Memory? memory) {
    if (memory == null || !memory.isGenerating) return _stop();
    _timer ??= Timer.periodic(generatingMemoryPollInterval, (_) => _poll());
  }

  Future<void> _poll() async {
    if (_polling) return;
    _polling = true;
    Memory? memory;
    final error = await callApi(() async {
      memory = await ref
          .read(memoriesRepositoryProvider)
          .get(_args.albumId, _args.memoryId);
    }, 'al revisar un recuerdo que se genera');
    _polling = false;
    if (!ref.mounted) return;
    // Un error de red se reintenta en la vuelta siguiente.
    if (error != null && error.code != ApiErrorCode.notFound) return;
    final list = ref.read(albumMemoriesProvider(_args.albumId).notifier);
    if (memory case final memory?) {
      if (memory.isGenerating) return;
      list.replaced(memory);
    } else {
      list.removed(_args.memoryId);
    }
    state = AsyncData(memory);
    _watch(memory);
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }
}

final memoryProvider = AsyncNotifierProvider.autoDispose
    .family<MemoryViewModel, Memory?, MemoryArgs>(
      MemoryViewModel.new,
      // Sin reintentos solos: "Reintentar" lo decide la persona.
      retry: (_, _) => null,
    );
