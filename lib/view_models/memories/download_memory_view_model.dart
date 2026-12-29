import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/memories_repository.dart';
import '../../repositories/photo_saver.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import '../report_unexpected.dart';
import 'memory_download_name.dart';
import 'memory_view_model.dart';

const memorySavedNotice = 'Recuerdo guardado en tu teléfono.';
const memoryDownloadedNotice = 'Recuerdo descargado.';
const memoryGoneMessage = 'Este recuerdo ya no está disponible.';
const memoryDownloadNetworkMessage =
    'No se pudo descargar el recuerdo. Revisa tu conexión e inténtalo de '
    'nuevo.';
const memorySaveDeniedMessage =
    'Para guardar recuerdos, Memories necesita permiso. Puedes darlo en '
    'Ajustes.';
const memorySaveNoSpaceMessage =
    'No hay espacio en el teléfono para guardar el recuerdo.';

/// "Descargar" en el visor (HU-06, P7, D105). El estado es true mientras
/// baja: el botón no se puede tocar otra vez.
class DownloadMemoryViewModel extends Notifier<bool> with SetIfMounted {
  DownloadMemoryViewModel(this._args);

  final MemoryArgs _args;

  @override
  bool build() => false;

  /// Baja la página [page] (desde 1) o, si es null, todas, una por una.
  /// Devuelve el aviso para la vista: el de éxito o el del error. Si falla
  /// a la mitad, las páginas ya guardadas se quedan.
  Future<String?> download(Memory memory, {int? page}) async {
    if (state) return null;
    state = true;
    // Se leen antes del await: la vista puede cerrarse mientras baja.
    final repository = ref.read(memoriesRepositoryProvider);
    final saver = ref.read(photoSaverProvider);
    final pages = page == null
        ? [for (var p = 1; p <= memory.pageCount; p++) p]
        : [page];
    String? message;
    for (final position in pages) {
      message = await _downloadPage(repository, saver, memory, position);
      if (message != null) break;
    }
    setIfMounted(false);
    return message ??
        (saver.savesToGallery ? memorySavedNotice : memoryDownloadedNotice);
  }

  Future<String?> _downloadPage(
    MemoriesRepository repository,
    PhotoSaver saver,
    Memory memory,
    int position,
  ) async {
    ApiFile? file;
    final error = await callApi(() async {
      file = await repository.downloadPage(
        _args.albumId,
        _args.memoryId,
        position,
      );
    }, 'al descargar un recuerdo');
    if (file case final file?) {
      final name = memoryDownloadName(memory.title, position, memory.pageCount);
      return _save(saver, file, name);
    }
    return switch (error?.code) {
      ApiErrorCode.notFound => _gone(),
      ApiErrorCode.network => memoryDownloadNetworkMessage,
      _ => AuthMessages.general(error ?? const ApiError(ApiErrorCode.unknown)),
    };
  }

  /// Otro lo borró: al pedirlo de nuevo, el visor dice que ya no está y la
  /// lista lo quita (D60).
  String _gone() {
    if (ref.mounted) ref.invalidate(memoryProvider(_args));
    return memoryGoneMessage;
  }

  static Future<String?> _save(
    PhotoSaver saver,
    ApiFile file,
    String name,
  ) async {
    try {
      await saver.save(file.bytes, name, file.contentType);
      return null;
    } on PhotoSaveError catch (error) {
      return switch (error.problem) {
        PhotoSaveProblem.denied => memorySaveDeniedMessage,
        PhotoSaveProblem.noSpace => memorySaveNoSpaceMessage,
      };
    } catch (error, stackTrace) {
      reportUnexpected(error, stackTrace, 'al guardar un recuerdo descargado');
      return AuthMessages.unexpected;
    }
  }
}

final downloadMemoryProvider = NotifierProvider.autoDispose
    .family<DownloadMemoryViewModel, bool, MemoryArgs>(
      DownloadMemoryViewModel.new,
    );
