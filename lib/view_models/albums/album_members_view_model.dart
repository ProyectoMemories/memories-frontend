import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/album.dart';
import '../../repositories/api_error.dart';
import '../../repositories/members_repository.dart';
import '../auth/auth_messages.dart';
import '../form_status.dart';
import 'album_notice.dart';

/// Las personas de un álbum, en "Miembros" (HU-13 a HU-15, design.md §11.2).
///
/// `null` es "no disponible": el álbum no existe o ya no soy miembro (404,
/// D60). Un fallo de conexión queda como `AsyncError`.
class AlbumMembersViewModel extends AsyncNotifier<List<AlbumMember>?> {
  AlbumMembersViewModel(this._albumId);

  final String _albumId;

  @override
  Future<List<AlbumMember>?> build() async {
    try {
      return await ref.read(membersRepositoryProvider).members(_albumId);
    } on ApiError catch (error) {
      if (error.code == ApiErrorCode.notFound) return null;
      rethrow;
    }
  }

  void reload() {
    if (ref.mounted) ref.invalidateSelf();
  }

  /// Cambia el rol (solo el dueño, RN-69). El resultado, bueno o malo, sale
  /// en el aviso de "Miembros": la hoja ya se cerró.
  Future<void> changeRole(AlbumMember member, AlbumRole role) async {
    if (member.role == role) return;
    final repository = ref.read(membersRepositoryProvider);
    final notice = ref.read(albumNoticeProvider.notifier);
    AlbumMember? updated;
    final error = await callApi(
      () async =>
          updated = await repository.changeRole(_albumId, member.userId, role),
      'al cambiar el rol de un miembro',
    );
    if (!ref.mounted) return;
    final changed = updated;
    if (changed != null) {
      _replace(changed);
      notice.show(roleChangedNotice(changed), AlbumNoticePlace.members);
      return;
    }
    switch (error?.code) {
      case ApiErrorCode.memberNotFound:
        reload();
        notice.show(memberGoneNotice, AlbumNoticePlace.members);
      case ApiErrorCode.notFound:
        state = const AsyncData(null);
      case _:
        notice.show(
          AuthMessages.general(error ?? const ApiError(ApiErrorCode.unknown)),
          AlbumNoticePlace.members,
        );
    }
  }

  /// Saca a un miembro (RN-27). Devuelve el mensaje de error para la hoja de
  /// confirmación, o null si salió bien (o si el álbum ya no está).
  Future<String?> remove(AlbumMember member) async {
    final repository = ref.read(membersRepositoryProvider);
    final notice = ref.read(albumNoticeProvider.notifier);
    final error = await callApi(
      () => repository.remove(_albumId, member.userId),
      'al sacar a un miembro',
    );
    if (!ref.mounted) return null;
    if (error?.code == ApiErrorCode.notFound) {
      state = const AsyncData(null);
      return null;
    }
    if (error != null) return AuthMessages.general(error);
    state = AsyncData([
      for (final item in state.value ?? const <AlbumMember>[])
        if (item.userId != member.userId) item,
    ]);
    notice.show(memberRemovedNotice(member), AlbumNoticePlace.members);
    return null;
  }

  void _replace(AlbumMember changed) {
    state = AsyncData([
      for (final item in state.value ?? const <AlbumMember>[])
        item.userId == changed.userId ? changed : item,
    ]);
  }
}

final albumMembersProvider = AsyncNotifierProvider.autoDispose
    .family<AlbumMembersViewModel, List<AlbumMember>?, String>(
      AlbumMembersViewModel.new,
      retry: (_, _) => null,
    );
