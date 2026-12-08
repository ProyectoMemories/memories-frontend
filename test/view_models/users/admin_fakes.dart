// Dobles de Administración compartidos por los tests (sin `main`).
import 'dart:async';

import 'package:memories/repositories/admin_repository.dart';

Account account(
  String username, {
  AccountState state = AccountState.active,
  bool isSuperuser = false,
}) => Account(
  id: 'id-$username',
  displayName: 'Nombre $username',
  username: username,
  email: '$username@correo.com',
  state: state,
  isSuperuser: isSuperuser,
);

/// Doble del repositorio: guarda cada pedido y responde lo que diga el test.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({List<Account>? accounts})
    : accounts = accounts ?? [account('ana'), account('luis')];

  final List<Account> accounts;
  final List<({String? search, String? cursor})> listCalls = [];
  final List<({AccountState? state, bool? superuser})> filterCalls = [];
  final List<String> actions = [];

  /// Si no es null, la lista responde con esto (para errores o esperas).
  Future<AccountPage> Function(String? search, String? cursor)? onList;

  /// Si no es null, suspender y levantar lanzan esto.
  Object? actionError;

  /// Si no es null, suspender y levantar esperan a que se complete.
  Completer<void>? actionGate;

  @override
  Future<AccountPage> listAccounts({
    String? search,
    AccountState? state,
    bool? superuser,
    String? cursor,
  }) {
    listCalls.add((search: search, cursor: cursor));
    filterCalls.add((state: state, superuser: superuser));
    final custom = onList;
    if (custom != null) return custom(search, cursor);
    final found = [
      for (final a in accounts)
        if ((search == null ||
                search.isEmpty ||
                a.username.startsWith(search)) &&
            (state == null || a.state == state) &&
            (superuser == null || a.isSuperuser == superuser))
          a,
    ];
    return Future.value(AccountPage(items: found, nextCursor: null));
  }

  @override
  Future<void> suspend(String accountId) => _act('suspend $accountId');

  @override
  Future<void> liftSuspension(String accountId) => _act('lift $accountId');

  Future<void> _act(String action) async {
    actions.add(action);
    await actionGate?.future;
    final error = actionError;
    if (error != null) throw error;
  }
}
