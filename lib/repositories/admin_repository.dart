import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memories_api/memories_api.dart';

import 'api_client.dart';
import 'api_error.dart';

/// Único punto de la app que usa las rutas del superusuario (design.md §11).
///
/// La API responde 404 a quien no es superusuario (D91): aquí llega como
/// [ApiErrorCode.notFound].
class AdminRepository {
  AdminRepository({required MemoriesApi api}) : _api = api.getAdminApi();

  /// La API devuelve de a 20 (su valor por defecto, design.md §11).
  static const pageSize = 20;

  final AdminApi _api;

  /// Una página de cuentas, de la más nueva a la más antigua (HU-08).
  ///
  /// [state] deja solo las cuentas en ese estado y [superuser] solo los
  /// superusuarios (true) o solo las cuentas normales (false).
  Future<AccountPage> listAccounts({
    String? search,
    AccountState? state,
    bool? superuser,
    String? cursor,
  }) async {
    final Response<AccountPageResponse> response;
    try {
      response = await _api.listAccountsApiV1AdminAccountsGet(
        q: (search == null || search.isEmpty) ? null : search,
        status: state == null ? null : _toStatus(state),
        superuser: superuser,
        cursor: cursor,
      );
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
    final body = response.data;
    if (body == null) throw const ApiError(ApiErrorCode.unknown);
    return AccountPage(
      items: [for (final item in body.items) _toAccount(item)],
      nextCursor: body.nextCursor,
    );
  }

  /// Suspende la cuenta (HU-09). Repetirlo no hace nada.
  Future<void> suspend(String accountId) => _call(
    () => _api.suspendAccountApiV1AdminAccountsAccountIdSuspendPost(
      accountId: accountId,
    ),
  );

  /// Levanta la suspensión (HU-09). Repetirlo no hace nada.
  Future<void> liftSuspension(String accountId) => _call(
    () => _api.liftSuspensionApiV1AdminAccountsAccountIdUnsuspendPost(
      accountId: accountId,
    ),
  );

  Future<void> _call(Future<Response<void>> Function() request) async {
    try {
      await request();
    } on DioException catch (error) {
      throw ApiError.fromDio(error);
    }
  }

  static Account _toAccount(AccountResponse body) => Account(
    id: body.id,
    displayName: '${body.firstName} ${body.paternalSurname}',
    username: body.username,
    email: body.email,
    state: _toState(body.status),
    isSuperuser: body.isSuperuser,
  );

  static AccountState _toState(AccountStatus status) => switch (status) {
    AccountStatus.unverified => AccountState.unverified,
    AccountStatus.active => AccountState.active,
    AccountStatus.deactivated => AccountState.deactivated,
    AccountStatus.suspended => AccountState.suspended,
    AccountStatus.pendingDeletion => AccountState.pendingDeletion,
    // Un estado que esta versión de la app no conoce.
    _ => throw const ApiError(ApiErrorCode.unknown),
  };

  static AccountStatus _toStatus(AccountState state) => switch (state) {
    AccountState.unverified => AccountStatus.unverified,
    AccountState.active => AccountStatus.active,
    AccountState.deactivated => AccountStatus.deactivated,
    AccountState.suspended => AccountStatus.suspended,
    AccountState.pendingDeletion => AccountStatus.pendingDeletion,
  };
}

/// Estado de una cuenta (RN-12), sin tipos del cliente generado.
enum AccountState {
  unverified('Sin verificar'),
  active('Activa'),
  deactivated('Desactivada'),
  suspended('Suspendida'),
  pendingDeletion('Se eliminará');

  const AccountState(this.label);

  final String label;
}

/// Una cuenta de la lista del superusuario. Solo datos de la cuenta (RN-02).
class Account {
  const Account({
    required this.id,
    required this.displayName,
    required this.username,
    required this.email,
    required this.state,
    required this.isSuperuser,
  });

  final String id;
  final String displayName;
  final String username;
  final String email;
  final AccountState state;
  final bool isSuperuser;
}

class AccountPage {
  const AccountPage({required this.items, required this.nextCursor});

  final List<Account> items;

  /// Para pedir la página siguiente; null en la última.
  final String? nextCursor;
}

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(api: ref.watch(memoriesApiProvider)),
);
